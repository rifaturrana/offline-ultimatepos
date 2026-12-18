<?php

namespace App\Http\Controllers;

use App\CourierSetting;
use App\CourierShipment;
use App\CourierShipmentEvent;
use App\Transaction;
use App\Utils\Courier\CourierManager;
use App\Utils\Courier\CourierUtil;
use App\Utils\Courier\Exceptions\CourierException;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use Illuminate\Http\Client\ConnectionException;

class CourierShipmentController extends Controller
{
    public function create(Request $request, $transactionId, CourierUtil $courierUtil)
    {
        $this->authorizeCourierSend();
        $businessId = (int) $request->session()->get('user.business_id');
        $transaction = $this->saleQuery($businessId, $transactionId)->with('contact')->firstOrFail();
        $this->assertFinalSale($transaction);
        $this->activeSetting($businessId);
        $this->assertNoActiveShipment($businessId, $transaction->id);

        $shippingFields = $transaction->shipping_address(true);
        $recipientName = $shippingFields['name'] ?? $transaction->contact->name;
        $recipientPhone = $transaction->contact->mobile;
        $recipientAddress = $transaction->shipping_address()
            ?: ($transaction->shipping_address ?: $transaction->contact->contact_address);
        $paymentTotal = (float) $transaction->payment_lines()->sum('amount');
        $codAmount = max(0, (float) $transaction->final_total - $paymentTotal);

        try {
            $courierUtil->normalizeBangladeshPhone((string) $recipientPhone);
        } catch (\InvalidArgumentException $exception) {
            // The form remains editable so the user can correct the contact's phone.
        }

        return view('sale_pos.partials.courier_send_modal', compact(
            'transaction',
            'recipientName',
            'recipientPhone',
            'recipientAddress',
            'codAmount'
        ));
    }

    public function store(Request $request, $transactionId, CourierUtil $courierUtil, CourierManager $courierManager)
    {
        $this->authorizeCourierSend();
        $validated = $request->validate([
            'recipient_name' => 'required|string|max:100',
            'recipient_phone' => 'required|string|max:40',
            'recipient_address' => 'required|string|max:490',
            'cod_amount' => 'required|numeric|min:0',
            'note' => 'nullable|string|max:480',
        ]);

        $businessId = (int) $request->session()->get('user.business_id');
        $transaction = $this->saleQuery($businessId, $transactionId)->with('contact')->firstOrFail();
        $this->assertFinalSale($transaction);
        $setting = $this->activeSetting($businessId);
        $this->assertNoActiveShipment($businessId, $transaction->id);

        if (empty($transaction->invoice_no)) {
            return response()->json([
                'success' => false,
                'msg' => __('lang_v1.courier_invoice_required'),
            ], 422);
        }

        try {
            $shipmentRequest = $courierUtil->buildShipmentRequest($transaction, $validated);
        } catch (\InvalidArgumentException $exception) {
            return response()->json(['success' => false, 'msg' => $exception->getMessage()], 422);
        }

        $activeSendKey = $businessId.':'.$transaction->id.':steadfast';
        $requestPayload = [
            'invoice' => $shipmentRequest->merchantOrderId,
            'recipient_name' => $shipmentRequest->recipientName,
            'recipient_phone' => $shipmentRequest->recipientPhone,
            'recipient_address' => $shipmentRequest->recipientAddress,
            'cod_amount' => $shipmentRequest->codAmount,
            'note' => $shipmentRequest->note,
        ];

        try {
            $shipment = CourierShipment::create([
                'business_id' => $businessId,
                'transaction_id' => $transaction->id,
                'provider' => 'steadfast',
                'merchant_order_id' => $shipmentRequest->merchantOrderId,
                'status' => 'pending',
                'active_send_key' => $activeSendKey,
                'cod_amount' => $shipmentRequest->codAmount,
                'recipient_name' => $shipmentRequest->recipientName,
                'recipient_phone' => $shipmentRequest->recipientPhone,
                'recipient_address' => $shipmentRequest->recipientAddress,
                'request_payload' => $requestPayload,
                'created_by' => auth()->id(),
            ]);
        } catch (QueryException $exception) {
            if ($exception->getCode() === '23000') {
                return response()->json([
                    'success' => false,
                    'msg' => __('lang_v1.courier_already_sent'),
                ], 409);
            }

            throw $exception;
        }

        $provider = $courierManager->resolve('steadfast', $businessId);

        try {
            $result = $provider->createShipment($shipmentRequest);
            $rawStatus = (string) data_get($result->raw, 'consignment.status', 'in_review');
            $shipment->consignment_id = $result->consignmentId;
            $shipment->tracking_code = $result->trackingCode;
            $shipment->raw_status = $rawStatus;
            $shipment->status = $provider->mapStatus($rawStatus);
            $shipment->response_payload = $result->raw;
            $shipment->error_message = null;
            $shipment->save();

            $transaction->shipping_status = 'shipped';
            $transaction->save();

            $this->recordEvent($shipment, $shipment->status, $rawStatus, $result->raw);

            return response()->json([
                'success' => true,
                'msg' => __('lang_v1.courier_shipment_created'),
                'tracking_code' => $shipment->tracking_code,
            ]);
        } catch (ConnectionException $exception) {
            return $this->markAmbiguousFailure($shipment, $exception->getMessage());
        } catch (CourierException $exception) {
            if ($exception->httpStatus !== null && $exception->httpStatus >= 400 && $exception->httpStatus < 500) {
                $shipment->status = 'failed';
                $shipment->active_send_key = null;
                $shipment->error_message = $exception->getMessage();
                $shipment->save();
                $this->recordEvent($shipment, 'failed', (string) $exception->httpStatus, ['message' => $exception->getMessage()]);

                return response()->json([
                    'success' => false,
                    'msg' => $exception->getMessage(),
                    'retryable' => true,
                ], 422);
            }

            return $this->markAmbiguousFailure($shipment, $exception->getMessage());
        }
    }

    private function saleQuery(int $businessId, $transactionId)
    {
        return Transaction::where('business_id', $businessId)
            ->where('id', $transactionId)
            ->where('type', 'sell')
            ->where('status', 'final');
    }

    private function assertFinalSale(Transaction $transaction): void
    {
        if (! empty($transaction->is_quotation)) {
            abort(422, __('lang_v1.courier_final_sale_required'));
        }
    }

    private function activeSetting(int $businessId): CourierSetting
    {
        $setting = CourierSetting::where('business_id', $businessId)
            ->where('provider', 'steadfast')
            ->where('is_active', true)
            ->first();

        if (! $setting || empty($setting->credentials['api_key']) || empty($setting->credentials['secret_key'])) {
            abort(422, __('lang_v1.courier_credentials_required'));
        }

        return $setting;
    }

    private function assertNoActiveShipment(int $businessId, int $transactionId): void
    {
        $activeShipmentExists = CourierShipment::where('business_id', $businessId)
            ->where('transaction_id', $transactionId)
            ->where('provider', 'steadfast')
            ->whereNotIn('status', ['cancelled', 'returned', 'failed'])
            ->exists();

        if ($activeShipmentExists) {
            abort(409, __('lang_v1.courier_already_sent'));
        }
    }

    private function authorizeCourierSend(): void
    {
        if (! auth()->user()->can('courier.send')) {
            abort(403, 'Unauthorized action.');
        }
    }

    private function markAmbiguousFailure(CourierShipment $shipment, string $message)
    {
        $shipment->status = 'unknown';
        $shipment->raw_status = 'unknown';
        $shipment->error_message = __('lang_v1.courier_ambiguous_failure');
        $shipment->save();
        $this->recordEvent($shipment, 'unknown', 'unknown', ['message' => $message]);

        return response()->json([
            'success' => false,
            'msg' => __('lang_v1.courier_ambiguous_failure'),
            'retryable' => false,
        ], 502);
    }

    private function recordEvent(CourierShipment $shipment, string $status, string $rawStatus, array $payload): void
    {
        CourierShipmentEvent::create([
            'business_id' => $shipment->business_id,
            'shipment_id' => $shipment->id,
            'status' => $status,
            'raw_status' => $rawStatus,
            'payload' => $payload,
            'source' => 'manual',
            'created_at' => now(),
        ]);
    }
}
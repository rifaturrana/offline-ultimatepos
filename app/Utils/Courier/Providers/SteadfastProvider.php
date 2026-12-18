<?php

namespace App\Utils\Courier\Providers;

use App\CourierSetting;
use App\CourierShipment;
use App\Utils\Courier\CourierProviderInterface;
use App\Utils\Courier\DTO\ShipmentRequest;
use App\Utils\Courier\DTO\ShipmentResult;
use App\Utils\Courier\DTO\ShipmentStatus;
use App\Utils\Courier\Exceptions\CourierException;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Http\Client\RequestException;
use Illuminate\Http\Client\Response;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class SteadfastProvider implements CourierProviderInterface
{
    public function __construct(private CourierSetting $setting)
    {
    }

    public function key(): string
    {
        return 'steadfast';
    }

    public function testConnection(): bool
    {
        try {
            $this->assertSuccessful($this->http('GET')->get($this->url('get_balance')), 'connection test');

            return true;
        } catch (\Throwable $exception) {
            return false;
        }
    }

    public function createShipment(ShipmentRequest $request): ShipmentResult
    {
        $payload = [
            'invoice' => $request->merchantOrderId,
            'recipient_name' => $request->recipientName,
            'recipient_phone' => $request->recipientPhone,
            'recipient_address' => $request->recipientAddress,
            'cod_amount' => max(0, $request->codAmount),
            'note' => $request->note ?? '',
        ];

        $responsePayload = $this->assertSuccessful(
            $this->http('POST')->post($this->url('create_order'), $payload),
            'create shipment'
        );
        $consignment = data_get($responsePayload, 'consignment')
            ?? data_get($responsePayload, 'data')
            ?? $responsePayload;
        $consignmentId = data_get($consignment, 'consignment_id');
        $trackingCode = data_get($consignment, 'tracking_code');

        if ($consignmentId === null && $trackingCode === null) {
            throw new CourierException('Steadfast did not return a consignment or tracking identifier.');
        }

        return new ShipmentResult(
            $consignmentId === null ? null : (string) $consignmentId,
            $trackingCode === null ? null : (string) $trackingCode,
            $responsePayload
        );
    }

    public function getStatus(CourierShipment $shipment): ShipmentStatus
    {
        if (! empty($shipment->consignment_id)) {
            $path = 'status_by_cid/'.rawurlencode($shipment->consignment_id);
        } elseif (! empty($shipment->tracking_code)) {
            $path = 'status_by_trackingcode/'.rawurlencode($shipment->tracking_code);
        } else {
            $path = 'status_by_invoice/'.rawurlencode($shipment->merchant_order_id);
        }

        $payload = $this->assertSuccessful($this->http('GET')->get($this->url($path)), 'status lookup');
        $rawStatus = (string) (data_get($payload, 'delivery_status')
            ?? data_get($payload, 'consignment.delivery_status')
            ?? data_get($payload, 'data.delivery_status')
            ?? 'unknown');

        return new ShipmentStatus($this->mapStatus($rawStatus), $rawStatus, $payload);
    }

    public function mapStatus(string $rawStatus): string
    {
        $status = strtolower(str_replace([' ', '-'], '_', trim($rawStatus)));

        return [
            'pending' => 'pending',
            'in_review' => 'in_review',
            'picked_up' => 'picked_up',
            'in_transit' => 'in_transit',
            'delivered' => 'delivered',
            'partial_delivered' => 'partial_delivered',
            'cancelled' => 'cancelled',
            'canceled' => 'cancelled',
            'returned' => 'returned',
            'hold' => 'hold',
        ][$status] ?? 'unknown';
    }

    public function parseWebhook(Request $request): ?ShipmentStatus
    {
        return null;
    }

    public function requiresLocation(): bool
    {
        return false;
    }

    private function http(string $method): PendingRequest
    {
        $credentials = $this->setting->credentials ?? [];
        if (empty($credentials['api_key']) || empty($credentials['secret_key'])) {
            throw new CourierException('Steadfast API credentials are not configured.');
        }

        $request = Http::acceptJson()
            ->withHeaders([
                'Api-Key' => $credentials['api_key'],
                'Secret-Key' => $credentials['secret_key'],
                'Content-Type' => 'application/json',
            ])
            ->timeout(max(1, (int) config('courier.steadfast.timeout', 15)))
            ->connectTimeout(max(1, (int) config('courier.steadfast.connect_timeout', 10)));

        if ($method === 'GET') {
            $retryTimes = max(1, (int) config('courier.steadfast.retry_times', 2));
            $retrySleep = max(0, (int) config('courier.steadfast.retry_sleep', 200));

            $request->retry(
                $retryTimes,
                $retrySleep,
                function ($exception) {
                    return $exception instanceof ConnectionException
                        || ($exception instanceof RequestException && $exception->response->serverError());
                },
                throw: false
            );
        }

        return $request;
    }

    private function url(string $path): string
    {
        $baseUrl = rtrim((string) config('courier.steadfast.base_url'), '/');
        if (parse_url($baseUrl, PHP_URL_SCHEME) !== 'https') {
            throw new CourierException('Steadfast API base URL must use HTTPS.');
        }

        return $baseUrl.'/'.ltrim($path, '/');
    }

    private function assertSuccessful(Response $response, string $operation): array
    {
        $payload = $response->json();
        $apiStatus = data_get($payload, 'status');
        $apiSucceeded = $apiStatus === null || in_array(strtolower((string) $apiStatus), ['200', 'success', 'true'], true);

        if (! $response->successful() || ! $apiSucceeded || ! is_array($payload)) {
            $message = data_get($payload, 'message');
            $detail = is_string($message) && trim($message) !== '' ? ': '.trim($message) : '';

            $errorStatus = ! $response->successful()
                ? $response->status()
                : (is_numeric($apiStatus) ? (int) $apiStatus : $response->status());

            throw new CourierException('Steadfast '.$operation.' failed with HTTP '.$errorStatus.$detail.'.', $errorStatus);
        }

        return $payload;
    }
}
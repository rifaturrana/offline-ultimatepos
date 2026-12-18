<?php

namespace App\Utils\Courier;

use App\Transaction;
use App\Utils\Courier\DTO\ShipmentRequest;
use InvalidArgumentException;

class CourierUtil
{
    public function buildShipmentRequest(Transaction $transaction, array $input): ShipmentRequest
    {
        $contact = $transaction->contact;
        $shippingFields = $transaction->shipping_address(true);
        $structuredAddress = trim((string) $transaction->shipping_address());
        $storedAddress = trim((string) $transaction->shipping_address);
        $contactAddress = trim((string) ($contact->contact_address ?? ''));
        $recipientAddress = $input['recipient_address']
            ?? ($structuredAddress ?: ($storedAddress ?: $contactAddress));
        $recipientName = $input['recipient_name']
            ?? ($shippingFields['name'] ?? ($contact->name ?? ''));
        $recipientPhone = $input['recipient_phone'] ?? ($contact->mobile ?? '');
        $codAmount = array_key_exists('cod_amount', $input)
            ? (float) $input['cod_amount']
            : max(0, (float) $transaction->final_total - (float) $transaction->payment_lines()->sum('amount'));

        return new ShipmentRequest(
            (string) $transaction->invoice_no,
            trim((string) $recipientName),
            $this->normalizeBangladeshPhone((string) $recipientPhone),
            trim((string) $recipientAddress),
            max(0, $codAmount),
            isset($input['note']) ? trim((string) $input['note']) : null
        );
    }

    public function normalizeBangladeshPhone(string $phone): string
    {
        $phone = preg_replace('/[\s().-]+/', '', trim($phone));

        if (str_starts_with($phone, '+880')) {
            $phone = '0'.substr($phone, 4);
        } elseif (str_starts_with($phone, '880')) {
            $phone = '0'.substr($phone, 3);
        }

        if (! preg_match('/^01[3-9][0-9]{8}$/', $phone)) {
            throw new InvalidArgumentException(__('lang_v1.courier_phone_invalid'));
        }

        return $phone;
    }
}
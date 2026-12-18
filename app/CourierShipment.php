<?php

namespace App;

use Illuminate\Database\Eloquent\Model;

class CourierShipment extends Model
{
    protected $fillable = [
        'business_id',
        'transaction_id',
        'provider',
        'merchant_order_id',
        'consignment_id',
        'tracking_code',
        'status',
        'active_send_key',
        'raw_status',
        'cod_amount',
        'delivery_charge',
        'recipient_name',
        'recipient_phone',
        'recipient_address',
        'location',
        'request_payload',
        'response_payload',
        'error_message',
        'created_by',
    ];

    protected $casts = [
        'cod_amount' => 'decimal:4',
        'delivery_charge' => 'decimal:4',
        'location' => 'array',
        'request_payload' => 'array',
        'response_payload' => 'array',
    ];

    public function business()
    {
        return $this->belongsTo(Business::class);
    }

    public function transaction()
    {
        return $this->belongsTo(Transaction::class);
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function events()
    {
        return $this->hasMany(CourierShipmentEvent::class, 'shipment_id')->orderBy('created_at');
    }
}
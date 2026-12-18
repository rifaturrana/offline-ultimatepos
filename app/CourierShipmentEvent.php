<?php

namespace App;

use Illuminate\Database\Eloquent\Model;

class CourierShipmentEvent extends Model
{
    public $timestamps = false;

    protected $fillable = [
        'business_id',
        'shipment_id',
        'status',
        'raw_status',
        'payload',
        'source',
        'created_at',
    ];

    protected $casts = [
        'payload' => 'array',
        'created_at' => 'datetime',
    ];

    public function business()
    {
        return $this->belongsTo(Business::class);
    }

    public function shipment()
    {
        return $this->belongsTo(CourierShipment::class, 'shipment_id');
    }
}
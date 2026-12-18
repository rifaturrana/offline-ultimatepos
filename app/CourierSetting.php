<?php

namespace App;

use Illuminate\Database\Eloquent\Model;

class CourierSetting extends Model
{
    protected $fillable = [
        'business_id',
        'provider',
        'is_active',
        'credentials',
        'config',
        'token_data',
        'last_tested_at',
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'credentials' => 'encrypted:array',
        'config' => 'array',
        'token_data' => 'encrypted:array',
        'last_tested_at' => 'datetime',
    ];

    public function business()
    {
        return $this->belongsTo(Business::class);
    }
}
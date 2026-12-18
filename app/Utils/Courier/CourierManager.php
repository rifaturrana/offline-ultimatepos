<?php

namespace App\Utils\Courier;

use App\CourierSetting;
use App\Utils\Courier\Exceptions\CourierException;
use App\Utils\Courier\Providers\SteadfastProvider;

class CourierManager
{
    public function resolve(string $provider, int $businessId): CourierProviderInterface
    {
        $setting = CourierSetting::where('business_id', $businessId)
            ->where('provider', $provider)
            ->first();

        if (! $setting) {
            throw new CourierException('Courier settings were not found for this business.');
        }

        if ($provider === 'steadfast') {
            return new SteadfastProvider($setting);
        }

        throw new CourierException('Unsupported courier provider.');
    }
}
<?php

namespace App\Http\Controllers;

use App\CourierSetting;
use App\Utils\Courier\CourierManager;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class CourierSettingController extends Controller
{
    public function updateSteadfast(Request $request)
    {
        $this->authorizeCourierSettings();

        $validator = Validator::make($request->all(), [
            'api_key' => 'nullable|string|max:255',
            'secret_key' => 'nullable|string|max:255',
            'is_active' => 'sometimes|boolean',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'msg' => $validator->errors()->first(),
            ], 422);
        }

        $businessId = (int) $request->session()->get('user.business_id');
        $setting = CourierSetting::firstOrNew([
            'business_id' => $businessId,
            'provider' => 'steadfast',
        ]);
        $credentials = $setting->credentials ?? [];
        $apiKey = trim((string) $request->input('api_key', ''));
        $secretKey = trim((string) $request->input('secret_key', ''));

        if ($apiKey !== '') {
            $credentials['api_key'] = $apiKey;
        }
        if ($secretKey !== '') {
            $credentials['secret_key'] = $secretKey;
        }

        $isActive = $request->boolean('is_active');
        if ($isActive && (empty($credentials['api_key']) || empty($credentials['secret_key']))) {
            return response()->json([
                'success' => false,
                'msg' => __('lang_v1.courier_credentials_required'),
            ], 422);
        }

        if (($apiKey !== '' || $secretKey !== '') && (empty($credentials['api_key']) || empty($credentials['secret_key']))) {
            return response()->json([
                'success' => false,
                'msg' => __('lang_v1.courier_both_credentials_required'),
            ], 422);
        }

        $setting->business_id = $businessId;
        $setting->provider = 'steadfast';
        $setting->is_active = $isActive;
        $setting->credentials = $credentials ?: null;
        $setting->save();

        return response()->json([
            'success' => true,
            'configured' => ! empty($credentials['api_key']) && ! empty($credentials['secret_key']),
            'msg' => __('lang_v1.courier_settings_saved'),
        ]);
    }

    public function testSteadfast(Request $request, CourierManager $courierManager)
    {
        $this->authorizeCourierSettings();

        $businessId = (int) $request->session()->get('user.business_id');
        $setting = CourierSetting::where('business_id', $businessId)
            ->where('provider', 'steadfast')
            ->first();

        if (! $setting || empty($setting->credentials['api_key']) || empty($setting->credentials['secret_key'])) {
            return response()->json([
                'success' => false,
                'msg' => __('lang_v1.courier_credentials_required'),
            ], 422);
        }

        try {
            $connected = $courierManager->resolve('steadfast', $businessId)->testConnection();
            $setting->last_tested_at = now();
            $setting->save();
        } catch (\Throwable $exception) {
            $connected = false;
        }

        return response()->json([
            'success' => $connected,
            'msg' => $connected
                ? __('lang_v1.courier_connection_success')
                : __('lang_v1.courier_connection_failed'),
        ]);
    }

    private function authorizeCourierSettings(): void
    {
        if (! auth()->user()->can('courier.settings')) {
            abort(403, 'Unauthorized action.');
        }
    }
}
<?php

namespace Tests\Unit;

use App\CourierSetting;
use Tests\TestCase;

class CourierSettingTest extends TestCase
{
    public function test_credentials_and_token_data_are_encrypted_arrays(): void
    {
        $setting = new CourierSetting();
        $credentials = ['api_key' => 'test-secret'];
        $tokenData = ['access_token' => 'test-access-token'];

        $setting->credentials = $credentials;
        $setting->token_data = $tokenData;

        $this->assertSame($credentials, $setting->credentials);
        $this->assertSame($tokenData, $setting->token_data);
        $this->assertStringNotContainsString('test-secret', $setting->getAttributes()['credentials']);
        $this->assertStringNotContainsString('test-access-token', $setting->getAttributes()['token_data']);
    }
}
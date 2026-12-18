<?php

namespace Tests\Unit;

use App\Utils\Courier\CourierUtil;
use InvalidArgumentException;
use Tests\TestCase;

class CourierUtilTest extends TestCase
{
    /** @dataProvider validBangladeshPhones */
    public function test_normalizes_valid_bangladesh_mobile_numbers(string $input, string $expected): void
    {
        $this->assertSame($expected, (new CourierUtil())->normalizeBangladeshPhone($input));
    }

    public static function validBangladeshPhones(): array
    {
        return [
            'local format' => ['01712345678', '01712345678'],
            'plus country code' => ['+8801712345678', '01712345678'],
            'country code' => ['8801712345678', '01712345678'],
            'formatted number' => ['+880 171-234-5678', '01712345678'],
        ];
    }

    public function test_rejects_invalid_bangladesh_mobile_numbers(): void
    {
        $this->expectException(InvalidArgumentException::class);

        (new CourierUtil())->normalizeBangladeshPhone('01234567890');
    }
}
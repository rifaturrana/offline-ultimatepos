<?php

namespace App\Utils\Courier\DTO;

class ShipmentResult
{
    public function __construct(
        public ?string $consignmentId,
        public ?string $trackingCode,
        public array $raw = []
    ) {
    }
}
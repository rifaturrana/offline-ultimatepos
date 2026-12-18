<?php

namespace App\Utils\Courier\DTO;

class ShipmentStatus
{
    public function __construct(
        public string $status,
        public string $rawStatus,
        public array $raw = []
    ) {
    }
}
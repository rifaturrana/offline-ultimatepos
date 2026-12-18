<?php

namespace App\Utils\Courier\DTO;

class ShipmentRequest
{
    public function __construct(
        public string $merchantOrderId,
        public string $recipientName,
        public string $recipientPhone,
        public string $recipientAddress,
        public float $codAmount = 0,
        public ?string $note = null,
        public array $location = [],
        public array $options = []
    ) {
    }
}
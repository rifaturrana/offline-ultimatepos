<?php

namespace App\Utils\Courier;

use App\CourierShipment;
use App\Utils\Courier\DTO\ShipmentRequest;
use App\Utils\Courier\DTO\ShipmentResult;
use App\Utils\Courier\DTO\ShipmentStatus;
use Illuminate\Http\Request;

interface CourierProviderInterface
{
    public function key(): string;

    public function testConnection(): bool;

    public function createShipment(ShipmentRequest $request): ShipmentResult;

    public function getStatus(CourierShipment $shipment): ShipmentStatus;

    public function mapStatus(string $rawStatus): string;

    public function parseWebhook(Request $request): ?ShipmentStatus;

    public function requiresLocation(): bool;
}
<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use App\TaxRate;
use App\SellingPriceGroup;
use App\InvoiceLayout;
use App\InvoiceScheme;
use App\BusinessLocation;

class OfflineSyncController extends Controller
{
    public function heartbeat()
    {
        return response()->json([
            'online' => true,
            'server_time' => now()->toIso8601String(),
        ]);
    }

    public function status()
    {
        $businessId = request()->session()->get('user.business_id');

        return response()->json([
            'business_id' => $businessId,
            'server_time' => now()->toIso8601String(),
        ]);
    }

    public function snapshot(Request $request)
    {
        $businessId = $request->session()->get('user.business_id');
        $locationId = $request->input('location_id');

        $products = DB::table('variations')
            ->join('products', 'variations.product_id', '=', 'products.id')
            ->leftJoin('units', 'products.unit_id', '=', 'units.id')
            ->leftJoin('tax_rates', 'tax_rates.id', '=', 'products.tax')
            ->leftJoin('res_product_modifier_sets', 'res_product_modifier_sets.product_id', '=', 'products.id')
            ->leftJoin('variation_location_details', function ($join) use ($locationId) {
                $join->on('variation_location_details.variation_id', '=', 'variations.id')
                    ->when($locationId, function ($query) use ($locationId) {
                        $query->where('variation_location_details.location_id', $locationId);
                    });
            })
            ->where('products.business_id', $businessId)
            ->whereNull('variations.deleted_at')
            ->where('products.is_inactive', 0)
            ->where('products.not_for_selling', 0)
            ->select(
                'products.id as product_id',
                'variations.id as variation_id',
                'products.name',
                'products.type',
                'products.category_id',
                'products.sub_category_id',
                'products.brand_id',
                'products.image as product_image',
                'products.enable_stock',
                'products.enable_sr_no',
                'products.sku',
                'variations.sub_sku',
                'variations.name as variation',
                'variations.sell_price_inc_tax',
                'variations.default_sell_price as sell_price_exc_tax',
                'variations.default_sell_price',
                'products.tax as tax_id',
                'units.short_name as unit',
                'variations.product_variation_id',
                'tax_rates.amount as tax_percent',
                DB::raw('MAX(CASE WHEN res_product_modifier_sets.modifier_set_id IS NULL THEN 0 ELSE 1 END) as has_modifiers'),
                DB::raw('COALESCE(SUM(variation_location_details.qty_available), 0) as qty_available')
            )
            ->groupBy(
                'products.id', 'variations.id', 'products.name', 'products.type',
                'products.category_id', 'products.sub_category_id', 'products.brand_id', 'products.image',
                'products.enable_stock', 'products.enable_sr_no', 'products.sku', 'variations.sub_sku', 'variations.name',
                'variations.sell_price_inc_tax', 'variations.default_sell_price',
                'products.tax', 'units.short_name', 'variations.product_variation_id', 'tax_rates.amount'
            )
            ->orderBy('products.name')
            ->limit(10000)
            ->get();

        $customers = DB::table('contacts')
            ->leftJoin('customer_groups', 'customer_groups.id', '=', 'contacts.customer_group_id')
            ->where('contacts.business_id', $businessId)
            ->where('contacts.type', 'customer')
            ->whereNull('contacts.deleted_at')
            ->select(
                'contacts.id',
                'contacts.name',
                'contacts.supplier_business_name',
                'contacts.mobile',
                'contacts.email',
                'contacts.customer_group_id',
                'customer_groups.amount as discount_percent',
                'contacts.credit_limit',
                'contacts.balance',
                'customer_groups.price_calculation_type',
                'customer_groups.selling_price_group_id'
            )
            ->orderBy('contacts.name')
            ->limit(5000)
            ->get();

        $business = DB::table('business')->where('id', $businessId)->first();
        $location = $locationId ? BusinessLocation::find($locationId) : null;

        return response()->json([
            'success' => true,
            'server_time' => now()->toIso8601String(),
            'business_id' => $businessId,
            'location_id' => $locationId,
            'business' => $business,
            'location' => $location,
            'products' => $products,
            'customers' => $customers,
            'tax_rates' => TaxRate::forBusinessDropdown($businessId, true, true),
            'payment_types' => app(\App\Utils\ProductUtil::class)->payment_types(null, true, $businessId),
            'selling_price_groups' => SellingPriceGroup::forDropdown($businessId),
            'invoice_layouts' => InvoiceLayout::forDropdown($businessId),
            'invoice_schemes' => InvoiceScheme::forDropdown($businessId),
        ]);
    }

    public function syncSell(Request $request)
    {
        $uuid = $request->header('X-Client-UUID') ?: $request->input('client_uuid');
        if (empty($uuid)) {
            return response()->json(['success' => false, 'message' => 'Client UUID is required'], 422);
        }

        $existing = DB::table('offline_sync_records')->where('client_uuid', $uuid)->first();
        if ($existing && $existing->status === 'synced') {
            return response()->json([
                'success' => true,
                'transaction_id' => $existing->transaction_id,
                'duplicate' => true,
            ]);
        }

        $payload = $request->input('transaction');
        if (is_array($payload) && isset($payload['products']) && is_array($payload['products'])) {
            $products = [];
            foreach ($payload['products'] as $product) {
                if (!is_array($product) || empty($product)) {
                    continue;
                }

                $arrayLengths = [];
                foreach ($product as $value) {
                    if (is_array($value)) {
                        $arrayLengths[] = count($value);
                    }
                }

                if (empty($arrayLengths)) {
                    $products[] = $product;
                    continue;
                }

                $rowCount = max($arrayLengths);
                for ($index = 0; $index < $rowCount; $index++) {
                    $row = [];
                    foreach ($product as $field => $value) {
                        if (is_array($value)) {
                            $row[$field] = $value[$index] ?? ($value[0] ?? '');
                        } else {
                            $row[$field] = $value;
                        }
                    }
                    if (!empty($row['product_id']) || !empty($row['variation_id'])) {
                        $products[] = $row;
                    }
                }
            }
            $payload['products'] = array_values($products);
        }
        if (!is_array($payload) || empty($payload['products'])) {
            return response()->json(['success' => false, 'message' => 'Invalid offline transaction payload'], 422);
        }

        $payload['status'] = !empty($payload['status']) ? $payload['status'] : 'final';
        foreach ($payload['products'] as &$product) {
            if (is_array($product) && (empty($product['tax_id']) || trim((string) $product['tax_id']) === '')) {
                $product['tax_id'] = null;
            }
        }
        unset($product);

        if ($existing) {
            DB::table('offline_sync_records')->where('client_uuid', $uuid)->update([
                'status' => 'syncing',
                'payload' => json_encode($payload),
                'updated_at' => now(),
            ]);
        } else {
            DB::table('offline_sync_records')->insert([
                'client_uuid' => $uuid,
                'business_id' => $request->session()->get('user.business_id'),
                'location_id' => $payload['location_id'] ?? null,
                'status' => 'syncing',
                'payload' => json_encode($payload),
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }

        $syncRequest = Request::create('/pos', 'POST', $payload);
        $syncRequest->setLaravelSession($request->session());
        $syncRequest->setUserResolver($request->getUserResolver());

        try {
            $output = app(SellPosController::class)->store($syncRequest);

            if (is_array($output) && ($output['success'] ?? 0) == 1) {
                $transactionId = $output['transaction_id'] ?? null;
                DB::table('offline_sync_records')->where('client_uuid', $uuid)->update([
                    'status' => 'synced',
                    'transaction_id' => $transactionId,
                    'response' => json_encode($output),
                    'updated_at' => now(),
                ]);

                return response()->json([
                    'success' => true,
                    'transaction_id' => $transactionId,
                    'receipt' => $output['receipt'] ?? null,
                ]);
            }

            $message = is_array($output) ? ($output['msg'] ?? 'Sale validation failed') : 'Sale validation failed';
            $conflict = ($output['conflict'] ?? false) === true;
            if (!$conflict) {
                $conflictText = strtolower($message);
                $conflict = str_contains($conflictText, 'stock') || str_contains($conflictText, 'quantity') || str_contains($conflictText, 'credit limit') || str_contains($conflictText, 'invoice scheme');
            }
            DB::table('offline_sync_records')->where('client_uuid', $uuid)->update([
                'status' => $conflict ? 'conflict' : 'failed',
                'response' => json_encode(is_array($output) ? $output : ['message' => $message]),
                'updated_at' => now(),
            ]);

            return response()->json([
                'success' => false,
                'conflict' => $conflict,
                'conflict_type' => $conflict ? 'validation_conflict' : null,
                'message' => $message,
            ], $conflict ? 409 : 422);
        } catch (\Throwable $e) {
            report($e);
            $message = 'Server could not create the sale';
            if (config('app.debug')) {
                $message = $e->getMessage();
            }
            DB::table('offline_sync_records')->where('client_uuid', $uuid)->update([
                'status' => 'failed',
                'response' => json_encode([
                    'message' => $message,
                    'exception' => get_class($e),
                    'file' => $e->getFile(),
                    'line' => $e->getLine(),
                ]),
                'updated_at' => now(),
            ]);
            return response()->json([
                'success' => false,
                'conflict' => false,
                'conflict_type' => null,
                'message' => $message,
            ], 500);
        }
    }
}

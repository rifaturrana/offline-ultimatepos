<?php

namespace App\Http\Controllers;

use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class OfflineSyncMetricsController extends Controller
{
    public function index(Request $request)
    {
        $days = max(1, min(365, (int) $request->input('days', 7)));
        $businessId = $request->session()->get('user.business_id');
        $from = now()->subDays($days);

        $records = DB::table('offline_sync_records')
            ->where('business_id', $businessId)
            ->where('created_at', '>=', $from)
            ->get();

        $synced = $records->where('status', 'synced');
        $latencies = $synced->map(function ($record) {
            $created = Carbon::parse($record->created_at);
            $updated = Carbon::parse($record->updated_at);

            return max(0, $created->diffInMilliseconds($updated));
        })->filter(function ($latency) {
            return $latency >= 0;
        });

        $byDay = $records
            ->groupBy(function ($record) {
                return Carbon::parse($record->created_at)->format('Y-m-d');
            })
            ->map(function ($dayRecords) {
                return [
                    'synced' => $dayRecords->where('status', 'synced')->count(),
                    'failed' => $dayRecords->where('status', 'failed')->count(),
                    'conflict' => $dayRecords->where('status', 'conflict')->count(),
                ];
            })
            ->sortKeys()
            ->map(function ($values, $date) {
                $values['date'] = $date;

                return $values;
            })
            ->values();

        $total = $records->count();

        return response()->json([
            'success' => true,
            'days' => $days,
            'total' => $total,
            'synced' => $synced->count(),
            'failed' => $records->where('status', 'failed')->count(),
            'conflict' => $records->where('status', 'conflict')->count(),
            'pending' => $records->whereIn('status', ['pending', 'syncing'])->count(),
            'success_rate' => $total > 0
                ? round(($synced->count() / $total) * 100, 2)
                : 0,
            'avg_sync_latency_ms' => $latencies->count() > 0
                ? (int) round($latencies->avg())
                : 0,
            'by_day' => $byDay,
        ]);
    }
}

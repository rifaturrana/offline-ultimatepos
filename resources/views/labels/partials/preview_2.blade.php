@php
    $label_width = (float) $paper_width;
    $label_height = (float) $paper_height;

    $content_padding_y = max(0.25, min(1, $label_height * 0.025));
    $content_padding_x = max(0.5, min(1.5, $label_width * 0.04));
    $business_font = max(6, min(24, (float) ($print['business_name_size'] ?? 12)));
    $product_font = max(6, min(24, (float) ($print['name_size'] ?? 12)));
    $variation_font = max(6, min(24, (float) ($print['variations_size'] ?? 10)));
    $price_font = max(6, min(24, (float) ($print['price_size'] ?? 10)));
    $packing_date_font = max(6, min(24, (float) ($print['packing_date_size'] ?? 10)));
    $lot_number_font = max(6, min(24, (float) ($print['lot_number_size'] ?? 10)));
    $exp_date_font = max(6, min(24, (float) ($print['exp_date_size'] ?? 10)));
    $sku_font = max(6, min(16, $label_height * 0.5));
    $barcode_height = max(2.4, min(18, $label_height * 0.24));
    $line_gap = max(0.15, min(0.8, $label_height * 0.025));
    $layout_scale = $label_height / 25;
    $custom_labels = json_decode(session('business.custom_labels'), true);
    $product_custom_fields = !empty($custom_labels['product']) ? $custom_labels['product'] : [];
@endphp
@foreach($page_products as $page_product)
<section class="label-page @if($is_last) label-page-last @endif">
    <div class="label-content">
        @if(!empty($print['business_name']))
            <div class="label-business">{{ $business_name }}</div>
        @endif

        @if(!empty($print['name']))
            <div class="label-product">{{ $page_product->product_actual_name }}</div>
        @endif

        @if(!empty($print['variations']) && $page_product->is_dummy != 1)
            <div class="label-variation">
                {{ $page_product->product_variation_name }}: {{ $page_product->variation_name }}
            </div>
        @endif

        @if(!empty($print['price']))
            <div class="label-price">
                @lang('lang_v1.price'):
                {{ session('currency')['symbol'] ?? '' }}
                @if(($print['price_type'] ?? 'inclusive') == 'inclusive')
                    {{ @num_format($page_product->sell_price_inc_tax) }}
                @else
                    {{ @num_format($page_product->default_sell_price) }}
                @endif
            </div>
        @endif

        @if(!empty($print['packing_date']) && !empty($page_product->packing_date))
            <div class="label-packing-date">
                @lang('lang_v1.packing_date'): {{ $page_product->packing_date }}
            </div>
        @endif

        @if(!empty($print['lot_number']) && !empty($page_product->lot_number))
            <div class="label-detail">
                @lang('lang_v1.lot_number'): {{ $page_product->lot_number }}
            </div>
        @endif

        @if(!empty($print['exp_date']) && !empty($page_product->exp_date))
            <div class="label-exp-date">
                @lang('product.exp_date'): {{ $page_product->exp_date }}
            </div>
        @endif

        @for($field_number = 1; $field_number <= 20; $field_number++)
            @php
                $field_name = 'product_custom_field' . $field_number;
                $field_value = $page_product->{$field_name} ?? null;
                $field_label = $product_custom_fields[$field_number - 1] ?? '';
                $field_font = max(6, min(24, (float) ($print[$field_name . '_size'] ?? 10)));
            @endphp
            @if(!empty($print[$field_name]) && !empty($field_value))
                <div class="label-detail" style="font-size: calc({{ $field_font }}px * var(--label-scale));">
                    @if(!empty($field_label))
                        {{ $field_label }}:
                    @endif
                    {{ $field_value }}
                </div>
            @endif
        @endfor

        @if(!empty($print['barcode']) && !empty($page_product->sub_sku))
            <img class="label-barcode" alt="{{ $page_product->sub_sku }}" src="data:image/svg+xml;base64,{{ base64_encode(DNS1D::getBarcodeSVG($page_product->sub_sku, $page_product->barcode_type ?: 'C128', 2, 90, 'black', false, true)) }}">
            <div class="label-sku">{{ $page_product->sub_sku }}</div>
        @endif
    </div>
</section>
@endforeach

<style type="text/css">
    html,
    body {
        margin: 0 !important;
        padding: 0 !important;
        background: #f3f4f6;
    }

    .label-page {
        --label-scale: {{ $layout_scale }};
        width: {{ $label_width }}mm;
        height: {{ $label_height }}mm;
        margin: 8mm auto;
        background: #fff;
        box-sizing: border-box;
        overflow: hidden;
        page-break-after: always;
        box-shadow: 0 6px 18px rgba(0, 0, 0, 0.28);
    }

    .label-page-last {
        page-break-after: auto;
    }

    .label-content {
        width: 100%;
        height: 100%;
        padding: {{ $content_padding_y }}mm {{ $content_padding_x }}mm;
        box-sizing: border-box;
        color: #000;
        font-family: Arial, Helvetica, sans-serif;
        text-align: center;
        overflow: hidden;
        display: flex;
        flex-direction: column;
        justify-content: center;
        align-items: center;
        gap: calc({{ $line_gap }}mm * var(--label-scale));
        position: relative;
        left: {{ $margin_left }}mm;
        transform: scale({{ $print_scale }});
        transform-origin: center center;
    }

    .label-content > div {
        width: 100%;
        min-width: 0;
        flex: 0 0 auto;
        line-height: 1.05;
        overflow-wrap: anywhere;
        word-break: break-word;
    }

    .label-business {
        font-size: calc({{ $business_font }}px * var(--label-scale));
        font-weight: 700;
        text-transform: uppercase;
    }

    .label-product {
        font-size: calc({{ $product_font }}px * var(--label-scale));
        font-weight: 700;
    }

    .label-variation {
        font-size: calc({{ $variation_font }}px * var(--label-scale));
    }

    .label-detail {
        font-size: calc({{ $lot_number_font }}px * var(--label-scale));
    }

    .label-exp-date {
        font-size: calc({{ $exp_date_font }}px * var(--label-scale));
    }

    .label-price {
        font-size: calc({{ $price_font }}px * var(--label-scale));
        font-weight: 700;
    }

    .label-packing-date {
        font-size: calc({{ $packing_date_font }}px * var(--label-scale));
    }

    .label-barcode {
        display: block;
        width: 90%;
        height: {{ $barcode_height }}mm;
        min-height: 2mm;
        flex: 0 0 auto;
        object-fit: fill;
    }

    .label-sku {
        font-size: calc({{ $sku_font }}px * var(--label-scale));
        line-height: 1;
        overflow-wrap: anywhere;
        word-break: break-all;
    }

    @media print {
        html,
        body {
            width: {{ $label_width }}mm !important;
            height: {{ $label_height }}mm !important;
            background: #fff !important;
        }

        .label-page {
            width: {{ $label_width }}mm !important;
            height: {{ $label_height }}mm !important;
            margin: 0 !important;
            box-shadow: none !important;
        }
    }

    @page {
        size: {{ $label_width }}mm {{ $label_height }}mm;
        margin: 0;
    }
</style>

<script>
    (function () {
        if (window.__labelAutoFitInstalled) {
            return;
        }
        window.__labelAutoFitInstalled = true;

        function fitLabels() {
            document.querySelectorAll('.label-page').forEach(function (label) {
                var content = label.querySelector('.label-content');
                var scale = parseFloat(window.getComputedStyle(label).getPropertyValue('--label-scale')) || 1;

                function overflows() {
                    return content.scrollHeight > content.clientHeight + 1
                        || content.scrollWidth > content.clientWidth + 1;
                }

                label.style.setProperty('--label-scale', scale);
                while (scale > 0.2 && overflows()) {
                    scale = Math.max(0.2, scale - 0.05);
                    label.style.setProperty('--label-scale', scale.toFixed(2));
                }
            });
        }

        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', fitLabels);
        } else {
            fitLabels();
        }
        window.addEventListener('beforeprint', fitLabels);
    })();
</script>

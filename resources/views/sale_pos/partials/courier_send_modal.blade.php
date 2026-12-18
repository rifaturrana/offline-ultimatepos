<div class="modal-dialog" role="document">
    <div class="modal-content">
        <div class="modal-header">
            <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
            <h4 class="modal-title">@lang('lang_v1.send_to_steadfast') #{{ $transaction->invoice_no }}</h4>
        </div>
        <div class="modal-body">
            <form id="courier_send_form" method="post" action="{{ route('sells.courier.store', [$transaction->id], false) }}" data-error-message="{{ __('lang_v1.courier_send_failed') }}">
                @csrf
                <div class="form-group">
                    {!! Form::label('recipient_name', __('lang_v1.recipient_name')) !!}
                    {!! Form::text('recipient_name', $recipientName, ['class' => 'form-control', 'required', 'maxlength' => 100]) !!}
                </div>
                <div class="form-group">
                    {!! Form::label('recipient_phone', __('lang_v1.recipient_phone')) !!}
                    {!! Form::text('recipient_phone', $recipientPhone, ['class' => 'form-control', 'required', 'maxlength' => 40]) !!}
                </div>
                <div class="form-group">
                    {!! Form::label('recipient_address', __('lang_v1.recipient_address')) !!}
                    {!! Form::textarea('recipient_address', $recipientAddress, ['class' => 'form-control', 'required', 'rows' => 3, 'maxlength' => 490]) !!}
                </div>
                <div class="form-group">
                    {!! Form::label('cod_amount', __('lang_v1.cod_amount')) !!}
                    {!! Form::number('cod_amount', $codAmount, ['class' => 'form-control', 'required', 'min' => 0, 'step' => '0.01']) !!}
                </div>
                <div class="form-group">
                    {!! Form::label('note', __('lang_v1.courier_note')) !!}
                    {!! Form::textarea('note', null, ['class' => 'form-control', 'rows' => 2, 'maxlength' => 480]) !!}
                </div>
                <div class="alert alert-warning">@lang('lang_v1.courier_live_booking_warning')</div>
                <div class="text-right">
                    <button type="button" class="btn btn-default" data-dismiss="modal">@lang('messages.close')</button>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-truck"></i> @lang('lang_v1.send_to_steadfast')
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
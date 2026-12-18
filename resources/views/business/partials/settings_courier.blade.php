@if(auth()->user()->can('courier.settings'))
    <div class="pos-tab-content">
        <div class="row">
            <div class="col-xs-12">
                <h3>@lang('lang_v1.courier')</h3>
                <h4>Steadfast</h4>
                <p>@lang('lang_v1.courier_secret_help')</p>

                <div class="form-group">
                    <label>
                        <input type="checkbox" id="steadfast_is_active" value="1" {{ ! empty($courier_setting) && $courier_setting->is_active ? 'checked' : '' }}>
                        @lang('lang_v1.enable_steadfast')
                    </label>
                </div>

                <div class="row">
                    <div class="col-sm-6">
                        <div class="form-group">
                            {!! Form::label('steadfast_api_key', __('lang_v1.steadfast_api_key')) !!}
                            <input type="password" id="steadfast_api_key" class="form-control" autocomplete="new-password" placeholder="{{ __('lang_v1.leave_blank_to_keep_saved') }}">
                        </div>
                    </div>
                    <div class="col-sm-6">
                        <div class="form-group">
                            {!! Form::label('steadfast_secret_key', __('lang_v1.steadfast_secret_key')) !!}
                            <input type="password" id="steadfast_secret_key" class="form-control" autocomplete="new-password" placeholder="{{ __('lang_v1.leave_blank_to_keep_saved') }}">
                        </div>
                    </div>
                </div>

                <p id="steadfast_configured" class="text-success {{ $steadfast_configured ? '' : 'hide' }}">
                    @lang('lang_v1.courier_credentials_saved')
                </p>

                <button type="button" class="btn btn-primary" id="save_steadfast_settings">
                    <i class="fa fa-save"></i> @lang('lang_v1.save_courier_settings')
                </button>
                <button type="button" class="btn btn-default" id="test_steadfast_connection" {{ $steadfast_configured ? '' : 'disabled' }}>
                    <i class="fa fa-plug"></i> @lang('lang_v1.test_courier_connection')
                </button>
            </div>
        </div>
    </div>
@endif
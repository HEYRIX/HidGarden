# TODO

## Weather Module — Done

- [x] **Pluggable architecture**: `BDWeatherSource` protocol + `BDWeatherSourceManager` singleton
- [x] **Open-Meteo data source**: Free API, no key needed, supports current + daily + hourly
- [x] **Open-Meteo JSON parsing**: WMO weather code mapping, full forecast/hourly parse
- [x] **Home page weather**: `BDWeatherAreaButton` shows state-aware messages
- [x] **Startup perf**: Network requests deferred to `viewDidAppear`
- [x] **`BDWeatherController` init**: Fixed infinite recursion
- [x] **Default location fallback**: Uses Beijing (39.9042, 116.4074) when geo unavailable
- [x] **JSON serialization**: Replaced YYKit `toSerializedDictObject()` with Foundation `JSONSerialization`
- [x] **Diagnostic logging**: Network errors / parse failures printed to console

## Remaining

- [ ] **中华万年历数据源**: `BDWeatherChineseCalendarSource` is a stub — needs real API integration
- [ ] **Baidu API JSON parser** (`BDWeatherDataObject` path): Commented out; `weatherDataInfo` never populated. Not critical since Open-Meteo covers all needs

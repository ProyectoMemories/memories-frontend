# memories_api.api.PlacesApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**reversePlaceApiV1PlacesReverseGet**](PlacesApi.md#reverseplaceapiv1placesreverseget) | **GET** /api/v1/places/reverse | Reverse Place
[**searchPlacesApiV1PlacesGet**](PlacesApi.md#searchplacesapiv1placesget) | **GET** /api/v1/places | Search Places


# **reversePlaceApiV1PlacesReverseGet**
> PlaceResponse reversePlaceApiV1PlacesReverseGet(lat, lon)

Reverse Place

El lugar del punto que se tocó en el mapa, con esas mismas coordenadas (P2).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPlacesApi();
final num lat = 8.14; // num | 
final num lon = 8.14; // num | 

try {
    final response = api.reversePlaceApiV1PlacesReverseGet(lat, lon);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PlacesApi->reversePlaceApiV1PlacesReverseGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **lat** | **num**|  | 
 **lon** | **num**|  | 

### Return type

[**PlaceResponse**](PlaceResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchPlacesApiV1PlacesGet**
> PlaceListResponse searchPlacesApiV1PlacesGet(q)

Search Places

Hasta 5 lugares de OpenStreetMap, en español si existe. Se busca al tocar \"Buscar\", no letra por letra (política de Nominatim).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPlacesApi();
final String q = q_example; // String | 

try {
    final response = api.searchPlacesApiV1PlacesGet(q);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PlacesApi->searchPlacesApiV1PlacesGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**|  | 

### Return type

[**PlaceListResponse**](PlaceListResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


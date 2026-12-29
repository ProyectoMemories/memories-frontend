# memories_api.api.MemoriesApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdDelete**](MemoriesApi.md#deletememoryapiv1albumsalbumidmemoriesmemoryiddelete) | **DELETE** /api/v1/albums/{album_id}/memories/{memory_id} | Delete Memory
[**generateMemoryApiV1AlbumsAlbumIdMemoriesPost**](MemoriesApi.md#generatememoryapiv1albumsalbumidmemoriespost) | **POST** /api/v1/albums/{album_id}/memories | Generate Memory
[**getMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdGet**](MemoriesApi.md#getmemoryapiv1albumsalbumidmemoriesmemoryidget) | **GET** /api/v1/albums/{album_id}/memories/{memory_id} | Get Memory
[**getMemoryPageFileApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionFileGet**](MemoriesApi.md#getmemorypagefileapiv1albumsalbumidmemoriesmemoryidpagespositionfileget) | **GET** /api/v1/albums/{album_id}/memories/{memory_id}/pages/{position}/file | Get Memory Page File
[**getMemoryPageThumbnailApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionThumbnailGet**](MemoriesApi.md#getmemorypagethumbnailapiv1albumsalbumidmemoriesmemoryidpagespositionthumbnailget) | **GET** /api/v1/albums/{album_id}/memories/{memory_id}/pages/{position}/thumbnail | Get Memory Page Thumbnail
[**listMemoriesApiV1AlbumsAlbumIdMemoriesGet**](MemoriesApi.md#listmemoriesapiv1albumsalbumidmemoriesget) | **GET** /api/v1/albums/{album_id}/memories | List Memories


# **deleteMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdDelete**
> deleteMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdDelete(albumId, memoryId)

Delete Memory

Borra el recuerdo con sus páginas; el dueño, o el editor que lo generó (HU-06, RN-33). No hay forma de editarlo (RN-58).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getMemoriesApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String memoryId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deleteMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdDelete(albumId, memoryId);
} on DioException catch (e) {
    print('Exception when calling MemoriesApi->deleteMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **memoryId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **generateMemoryApiV1AlbumsAlbumIdMemoriesPost**
> MemoryResponse generateMemoryApiV1AlbumsAlbumIdMemoriesPost(albumId, generateMemoryRequest)

Generate Memory

Genera un recuerdo; el dueño y los editores (HU-01, HU-02, RN-33). Responde enseguida con status generating: las páginas se arman después (P1). La app consulta GET …/{memory_id} hasta que esté listo.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getMemoriesApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final GenerateMemoryRequest generateMemoryRequest = ; // GenerateMemoryRequest | 

try {
    final response = api.generateMemoryApiV1AlbumsAlbumIdMemoriesPost(albumId, generateMemoryRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MemoriesApi->generateMemoryApiV1AlbumsAlbumIdMemoriesPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **generateMemoryRequest** | [**GenerateMemoryRequest**](GenerateMemoryRequest.md)|  | 

### Return type

[**MemoryResponse**](MemoryResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdGet**
> MemoryResponse getMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdGet(albumId, memoryId)

Get Memory

Un recuerdo (HU-05).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getMemoriesApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String memoryId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdGet(albumId, memoryId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MemoriesApi->getMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **memoryId** | **String**|  | 

### Return type

[**MemoryResponse**](MemoryResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMemoryPageFileApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionFileGet**
> getMemoryPageFileApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionFileGet(albumId, memoryId, position)

Get Memory Page File

Una página en JPEG de 1440 × 1800 (HU-05).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getMemoriesApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String memoryId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final int position = 56; // int | 1 es la primera página.

try {
    api.getMemoryPageFileApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionFileGet(albumId, memoryId, position);
} on DioException catch (e) {
    print('Exception when calling MemoriesApi->getMemoryPageFileApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionFileGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **memoryId** | **String**|  | 
 **position** | **int**| 1 es la primera página. | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/jpeg, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMemoryPageThumbnailApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionThumbnailGet**
> getMemoryPageThumbnailApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionThumbnailGet(albumId, memoryId, position)

Get Memory Page Thumbnail

La misma página a 480 px de ancho, para la lista (HU-05).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getMemoriesApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String memoryId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final int position = 56; // int | 1 es la primera página.

try {
    api.getMemoryPageThumbnailApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionThumbnailGet(albumId, memoryId, position);
} on DioException catch (e) {
    print('Exception when calling MemoriesApi->getMemoryPageThumbnailApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionThumbnailGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **memoryId** | **String**|  | 
 **position** | **int**| 1 es la primera página. | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/jpeg, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMemoriesApiV1AlbumsAlbumIdMemoriesGet**
> MemoryPageResponse listMemoriesApiV1AlbumsAlbumIdMemoriesGet(albumId, cursor)

List Memories

Los recuerdos, del más reciente al más antiguo, de 30 en 30 (HU-04). Los ven todos los miembros (RN-60).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getMemoriesApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cursor = cursor_example; // String | next_cursor de la página anterior.

try {
    final response = api.listMemoriesApiV1AlbumsAlbumIdMemoriesGet(albumId, cursor);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MemoriesApi->listMemoriesApiV1AlbumsAlbumIdMemoriesGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **cursor** | **String**| next_cursor de la página anterior. | [optional] 

### Return type

[**MemoryPageResponse**](MemoryPageResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


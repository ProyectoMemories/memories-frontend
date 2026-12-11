# memories_api.api.AlbumsApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addAlbumTagApiV1AlbumsAlbumIdTagsPost**](AlbumsApi.md#addalbumtagapiv1albumsalbumidtagspost) | **POST** /api/v1/albums/{album_id}/tags | Add Album Tag
[**createAlbumApiV1AlbumsPost**](AlbumsApi.md#createalbumapiv1albumspost) | **POST** /api/v1/albums | Create Album
[**deleteAlbumApiV1AlbumsAlbumIdDelete**](AlbumsApi.md#deletealbumapiv1albumsalbumiddelete) | **DELETE** /api/v1/albums/{album_id} | Delete Album
[**getAlbumApiV1AlbumsAlbumIdGet**](AlbumsApi.md#getalbumapiv1albumsalbumidget) | **GET** /api/v1/albums/{album_id} | Get Album
[**listMyAlbumsApiV1AlbumsGet**](AlbumsApi.md#listmyalbumsapiv1albumsget) | **GET** /api/v1/albums | List My Albums
[**removeAlbumTagApiV1AlbumsAlbumIdTagsNameDelete**](AlbumsApi.md#removealbumtagapiv1albumsalbumidtagsnamedelete) | **DELETE** /api/v1/albums/{album_id}/tags/{name} | Remove Album Tag
[**updateAlbumApiV1AlbumsAlbumIdPatch**](AlbumsApi.md#updatealbumapiv1albumsalbumidpatch) | **PATCH** /api/v1/albums/{album_id} | Update Album


# **addAlbumTagApiV1AlbumsAlbumIdTagsPost**
> AlbumTagsResponse addAlbumTagApiV1AlbumsAlbumIdTagsPost(albumId, addTagRequest)

Add Album Tag

Pone una etiqueta; el dueño y los editores (HU-06, RN-05). Si ya estaba, no cambia nada. Hasta 10 por álbum (HU-09, RN-75). Devuelve las etiquetas del álbum.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final AddTagRequest addTagRequest = ; // AddTagRequest | 

try {
    final response = api.addAlbumTagApiV1AlbumsAlbumIdTagsPost(albumId, addTagRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->addAlbumTagApiV1AlbumsAlbumIdTagsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **addTagRequest** | [**AddTagRequest**](AddTagRequest.md)|  | 

### Return type

[**AlbumTagsResponse**](AlbumTagsResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createAlbumApiV1AlbumsPost**
> AlbumResponse createAlbumApiV1AlbumsPost(createAlbumRequest)

Create Album

Crea un álbum; quien lo crea es su dueño (HU-01, RN-03).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final CreateAlbumRequest createAlbumRequest = ; // CreateAlbumRequest | 

try {
    final response = api.createAlbumApiV1AlbumsPost(createAlbumRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->createAlbumApiV1AlbumsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createAlbumRequest** | [**CreateAlbumRequest**](CreateAlbumRequest.md)|  | 

### Return type

[**AlbumResponse**](AlbumResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteAlbumApiV1AlbumsAlbumIdDelete**
> deleteAlbumApiV1AlbumsAlbumIdDelete(albumId)

Delete Album

Borra el álbum con todo su contenido; solo el dueño (HU-05, RN-26).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deleteAlbumApiV1AlbumsAlbumIdDelete(albumId);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->deleteAlbumApiV1AlbumsAlbumIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAlbumApiV1AlbumsAlbumIdGet**
> AlbumResponse getAlbumApiV1AlbumsAlbumIdGet(albumId)

Get Album

Un álbum mío o del que soy miembro (HU-03).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.getAlbumApiV1AlbumsAlbumIdGet(albumId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->getAlbumApiV1AlbumsAlbumIdGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 

### Return type

[**AlbumResponse**](AlbumResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyAlbumsApiV1AlbumsGet**
> AlbumPageResponse listMyAlbumsApiV1AlbumsGet(limit, cursor)

List My Albums

Mis álbumes, del más nuevo al más antiguo (HU-02).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final int limit = 56; // int | 
final String cursor = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | next_cursor de la página anterior.

try {
    final response = api.listMyAlbumsApiV1AlbumsGet(limit, cursor);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->listMyAlbumsApiV1AlbumsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **cursor** | **String**| next_cursor de la página anterior. | [optional] 

### Return type

[**AlbumPageResponse**](AlbumPageResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeAlbumTagApiV1AlbumsAlbumIdTagsNameDelete**
> removeAlbumTagApiV1AlbumsAlbumIdTagsNameDelete(albumId, name)

Remove Album Tag

Quita una etiqueta: el dueño, cualquiera; el editor, las suyas (HU-08, RN-72). Si el álbum no la tenía, 204 igual.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String name = name_example; // String | 

try {
    api.removeAlbumTagApiV1AlbumsAlbumIdTagsNameDelete(albumId, name);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->removeAlbumTagApiV1AlbumsAlbumIdTagsNameDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **name** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateAlbumApiV1AlbumsAlbumIdPatch**
> AlbumResponse updateAlbumApiV1AlbumsAlbumIdPatch(albumId, updateAlbumRequest)

Update Album

Cambia los datos que lleguen; solo el dueño (HU-04, RN-05).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final UpdateAlbumRequest updateAlbumRequest = ; // UpdateAlbumRequest | 

try {
    final response = api.updateAlbumApiV1AlbumsAlbumIdPatch(albumId, updateAlbumRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->updateAlbumApiV1AlbumsAlbumIdPatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **updateAlbumRequest** | [**UpdateAlbumRequest**](UpdateAlbumRequest.md)|  | 

### Return type

[**AlbumResponse**](AlbumResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


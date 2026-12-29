# memories_api.api.DescriptionsApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**arrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut**](DescriptionsApi.md#arrangetextsapiv1albumsalbumiddescriptionsorderput) | **PUT** /api/v1/albums/{album_id}/descriptions/order | Arrange Texts
[**changeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch**](DescriptionsApi.md#changedescriptionapiv1albumsalbumiddescriptionsdescriptionidpatch) | **PATCH** /api/v1/albums/{album_id}/descriptions/{description_id} | Change Description
[**deleteDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdDelete**](DescriptionsApi.md#deletedescriptionapiv1albumsalbumiddescriptionsdescriptioniddelete) | **DELETE** /api/v1/albums/{album_id}/descriptions/{description_id} | Delete Description
[**listDescriptionsApiV1AlbumsAlbumIdDescriptionsGet**](DescriptionsApi.md#listdescriptionsapiv1albumsalbumiddescriptionsget) | **GET** /api/v1/albums/{album_id}/descriptions | List Descriptions
[**setPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut**](DescriptionsApi.md#setphotodescriptionapiv1albumsalbumidphotosphotoiddescriptionput) | **PUT** /api/v1/albums/{album_id}/photos/{photo_id}/description | Set Photo Description
[**writeDescriptionApiV1AlbumsAlbumIdDescriptionsPost**](DescriptionsApi.md#writedescriptionapiv1albumsalbumiddescriptionspost) | **POST** /api/v1/albums/{album_id}/descriptions | Write Description


# **arrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut**
> arrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut(albumId, arrangeTextsRequest)

Arrange Texts

Guarda el orden de los textos sueltos (HU-47, RN-94): el dueño y los editores. Las páginas pedidas antes dan 409 `text_order_changed`.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getDescriptionsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ArrangeTextsRequest arrangeTextsRequest = ; // ArrangeTextsRequest | 

try {
    api.arrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut(albumId, arrangeTextsRequest);
} on DioException catch (e) {
    print('Exception when calling DescriptionsApi->arrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **arrangeTextsRequest** | [**ArrangeTextsRequest**](ArrangeTextsRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **changeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch**
> DescriptionResponse changeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch(albumId, descriptionId, descriptionRequest)

Change Description

Corrige un texto; solo quien lo escribió (HU-38, RN-90).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getDescriptionsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String descriptionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final DescriptionRequest descriptionRequest = ; // DescriptionRequest | 

try {
    final response = api.changeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch(albumId, descriptionId, descriptionRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DescriptionsApi->changeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **descriptionId** | **String**|  | 
 **descriptionRequest** | [**DescriptionRequest**](DescriptionRequest.md)|  | 

### Return type

[**DescriptionResponse**](DescriptionResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdDelete**
> deleteDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdDelete(albumId, descriptionId)

Delete Description

Borra un texto, suelto o de una foto; su autor o el dueño (HU-39, RN-54). Los recuerdos ya generados no cambian (RN-58).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getDescriptionsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String descriptionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deleteDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdDelete(albumId, descriptionId);
} on DioException catch (e) {
    print('Exception when calling DescriptionsApi->deleteDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **descriptionId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDescriptionsApiV1AlbumsAlbumIdDescriptionsGet**
> DescriptionPageResponse listDescriptionsApiV1AlbumsAlbumIdDescriptionsGet(albumId, cursor)

List Descriptions

Los textos sueltos en el orden del álbum, de 30 en 30 (HU-36, HU-46, RN-94). Los ven todos los miembros (RN-60).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getDescriptionsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cursor = cursor_example; // String | next_cursor de la página anterior.

try {
    final response = api.listDescriptionsApiV1AlbumsAlbumIdDescriptionsGet(albumId, cursor);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DescriptionsApi->listDescriptionsApiV1AlbumsAlbumIdDescriptionsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **cursor** | **String**| next_cursor de la página anterior. | [optional] 

### Return type

[**DescriptionPageResponse**](DescriptionPageResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut**
> DescriptionResponse setPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut(albumId, photoId, descriptionRequest)

Set Photo Description

Pone o reemplaza el texto de la foto; quien la subió o el dueño. El de otra persona, solo el dueño (HU-37, RN-91).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getDescriptionsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String photoId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final DescriptionRequest descriptionRequest = ; // DescriptionRequest | 

try {
    final response = api.setPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut(albumId, photoId, descriptionRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DescriptionsApi->setPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **photoId** | **String**|  | 
 **descriptionRequest** | [**DescriptionRequest**](DescriptionRequest.md)|  | 

### Return type

[**DescriptionResponse**](DescriptionResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **writeDescriptionApiV1AlbumsAlbumIdDescriptionsPost**
> DescriptionResponse writeDescriptionApiV1AlbumsAlbumIdDescriptionsPost(albumId, descriptionRequest)

Write Description

Escribe un texto suelto; el dueño y los editores (HU-35, RN-54).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getDescriptionsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final DescriptionRequest descriptionRequest = ; // DescriptionRequest | 

try {
    final response = api.writeDescriptionApiV1AlbumsAlbumIdDescriptionsPost(albumId, descriptionRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DescriptionsApi->writeDescriptionApiV1AlbumsAlbumIdDescriptionsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **descriptionRequest** | [**DescriptionRequest**](DescriptionRequest.md)|  | 

### Return type

[**DescriptionResponse**](DescriptionResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


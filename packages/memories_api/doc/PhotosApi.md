# memories_api.api.PhotosApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**arrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut**](PhotosApi.md#arrangephotosapiv1albumsalbumidphotosorderput) | **PUT** /api/v1/albums/{album_id}/photos/order | Arrange Photos
[**deletePhotoApiV1AlbumsAlbumIdPhotosPhotoIdDelete**](PhotosApi.md#deletephotoapiv1albumsalbumidphotosphotoiddelete) | **DELETE** /api/v1/albums/{album_id}/photos/{photo_id} | Delete Photo
[**getPhotoFileApiV1AlbumsAlbumIdPhotosPhotoIdFileGet**](PhotosApi.md#getphotofileapiv1albumsalbumidphotosphotoidfileget) | **GET** /api/v1/albums/{album_id}/photos/{photo_id}/file | Get Photo File
[**getPhotoThumbnailApiV1AlbumsAlbumIdPhotosPhotoIdThumbnailGet**](PhotosApi.md#getphotothumbnailapiv1albumsalbumidphotosphotoidthumbnailget) | **GET** /api/v1/albums/{album_id}/photos/{photo_id}/thumbnail | Get Photo Thumbnail
[**listPhotosApiV1AlbumsAlbumIdPhotosGet**](PhotosApi.md#listphotosapiv1albumsalbumidphotosget) | **GET** /api/v1/albums/{album_id}/photos | List Photos
[**updatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch**](PhotosApi.md#updatephotoapiv1albumsalbumidphotosphotoidpatch) | **PATCH** /api/v1/albums/{album_id}/photos/{photo_id} | Update Photo
[**uploadPhotoApiV1AlbumsAlbumIdPhotosPost**](PhotosApi.md#uploadphotoapiv1albumsalbumidphotospost) | **POST** /api/v1/albums/{album_id}/photos | Upload Photo


# **arrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut**
> arrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut(albumId, arrangePhotosRequest)

Arrange Photos

Guarda el orden de las fotos (HU-31, RN-88): el dueño y los editores, igual (D104). Las páginas pedidas antes dan 409 `photo_order_changed`.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPhotosApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ArrangePhotosRequest arrangePhotosRequest = ; // ArrangePhotosRequest | 

try {
    api.arrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut(albumId, arrangePhotosRequest);
} on DioException catch (e) {
    print('Exception when calling PhotosApi->arrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **arrangePhotosRequest** | [**ArrangePhotosRequest**](ArrangePhotosRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deletePhotoApiV1AlbumsAlbumIdPhotosPhotoIdDelete**
> deletePhotoApiV1AlbumsAlbumIdPhotosPhotoIdDelete(albumId, photoId)

Delete Photo

Borra la foto; quien la subió o el dueño (HU-19, RN-54).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPhotosApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String photoId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.deletePhotoApiV1AlbumsAlbumIdPhotosPhotoIdDelete(albumId, photoId);
} on DioException catch (e) {
    print('Exception when calling PhotosApi->deletePhotoApiV1AlbumsAlbumIdPhotosPhotoIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **photoId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPhotoFileApiV1AlbumsAlbumIdPhotosPhotoIdFileGet**
> getPhotoFileApiV1AlbumsAlbumIdPhotosPhotoIdFileGet(albumId, photoId)

Get Photo File

La foto original (HU-18).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPhotosApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String photoId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.getPhotoFileApiV1AlbumsAlbumIdPhotosPhotoIdFileGet(albumId, photoId);
} on DioException catch (e) {
    print('Exception when calling PhotosApi->getPhotoFileApiV1AlbumsAlbumIdPhotosPhotoIdFileGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **photoId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/jpeg, image/png, image/webp, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPhotoThumbnailApiV1AlbumsAlbumIdPhotosPhotoIdThumbnailGet**
> getPhotoThumbnailApiV1AlbumsAlbumIdPhotosPhotoIdThumbnailGet(albumId, photoId)

Get Photo Thumbnail

La miniatura JPEG de 480 px (HU-18, D98).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPhotosApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String photoId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.getPhotoThumbnailApiV1AlbumsAlbumIdPhotosPhotoIdThumbnailGet(albumId, photoId);
} on DioException catch (e) {
    print('Exception when calling PhotosApi->getPhotoThumbnailApiV1AlbumsAlbumIdPhotosPhotoIdThumbnailGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **photoId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/jpeg, image/png, image/webp, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPhotosApiV1AlbumsAlbumIdPhotosGet**
> PhotoPageResponse listPhotosApiV1AlbumsAlbumIdPhotosGet(albumId, cursor)

List Photos

En el orden del álbum (por posición, D104), de 30 en 30 (HU-18, HU-30).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPhotosApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String cursor = cursor_example; // String | next_cursor de la página anterior.

try {
    final response = api.listPhotosApiV1AlbumsAlbumIdPhotosGet(albumId, cursor);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PhotosApi->listPhotosApiV1AlbumsAlbumIdPhotosGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **cursor** | **String**| next_cursor de la página anterior. | [optional] 

### Return type

[**PhotoPageResponse**](PhotoPageResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch**
> PhotoResponse updatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch(albumId, photoId, updatePhotoRequest)

Update Photo

Cambia la fecha, el lugar o los dos; quien la subió o el dueño (HU-25, RN-83). Lo que no se manda no cambia.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPhotosApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String photoId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final UpdatePhotoRequest updatePhotoRequest = ; // UpdatePhotoRequest | 

try {
    final response = api.updatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch(albumId, photoId, updatePhotoRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PhotosApi->updatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **photoId** | **String**|  | 
 **updatePhotoRequest** | [**UpdatePhotoRequest**](UpdatePhotoRequest.md)|  | 

### Return type

[**PhotoResponse**](PhotoResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **uploadPhotoApiV1AlbumsAlbumIdPhotosPost**
> PhotoResponse uploadPhotoApiV1AlbumsAlbumIdPhotosPost(albumId, file, year, month, day, locationName, latitude, longitude)

Upload Photo

Sube una foto, con lugar si se quiere; el dueño y los editores (HU-17, HU-22, RN-05).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getPhotosApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final MultipartFile file = BINARY_DATA_HERE; // MultipartFile | JPEG, PNG o WebP de hasta 5 MB
final int year = 56; // int | Obligatorio, de 1900 al actual (RN-85)
final int month = 56; // int | 1 a 12; sin mes, solo el año (RN-85)
final int day = 56; // int | Opcional; pide el mes
final String locationName = locationName_example; // String | Lugar (HU-22): los tres campos juntos o ninguno (RN-84)
final num latitude = 8.14; // num | -90 a 90
final num longitude = 8.14; // num | -180 a 180

try {
    final response = api.uploadPhotoApiV1AlbumsAlbumIdPhotosPost(albumId, file, year, month, day, locationName, latitude, longitude);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PhotosApi->uploadPhotoApiV1AlbumsAlbumIdPhotosPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **file** | **MultipartFile**| JPEG, PNG o WebP de hasta 5 MB | 
 **year** | **int**| Obligatorio, de 1900 al actual (RN-85) | 
 **month** | **int**| 1 a 12; sin mes, solo el año (RN-85) | [optional] 
 **day** | **int**| Opcional; pide el mes | [optional] 
 **locationName** | **String**| Lugar (HU-22): los tres campos juntos o ninguno (RN-84) | [optional] 
 **latitude** | **num**| -90 a 90 | [optional] 
 **longitude** | **num**| -180 a 180 | [optional] 

### Return type

[**PhotoResponse**](PhotoResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: multipart/form-data
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


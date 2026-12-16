# memories_api.api.CoverApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getCoverApiV1AlbumsAlbumIdCoverGet**](CoverApi.md#getcoverapiv1albumsalbumidcoverget) | **GET** /api/v1/albums/{album_id}/cover | Get Cover
[**removeCoverApiV1AlbumsAlbumIdCoverDelete**](CoverApi.md#removecoverapiv1albumsalbumidcoverdelete) | **DELETE** /api/v1/albums/{album_id}/cover | Remove Cover
[**setCoverPhotoApiV1AlbumsAlbumIdCoverPut**](CoverApi.md#setcoverphotoapiv1albumsalbumidcoverput) | **PUT** /api/v1/albums/{album_id}/cover | Set Cover Photo
[**uploadCoverApiV1AlbumsAlbumIdCoverUploadPut**](CoverApi.md#uploadcoverapiv1albumsalbumidcoveruploadput) | **PUT** /api/v1/albums/{album_id}/cover/upload | Upload Cover


# **getCoverApiV1AlbumsAlbumIdCoverGet**
> getCoverApiV1AlbumsAlbumIdCoverGet(albumId)

Get Cover

Los bytes de la portada; 404 si el álbum no tiene (HU-20).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getCoverApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.getCoverApiV1AlbumsAlbumIdCoverGet(albumId);
} on DioException catch (e) {
    print('Exception when calling CoverApi->getCoverApiV1AlbumsAlbumIdCoverGet: $e\n');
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
 - **Accept**: image/jpeg, image/png, image/webp, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeCoverApiV1AlbumsAlbumIdCoverDelete**
> removeCoverApiV1AlbumsAlbumIdCoverDelete(albumId)

Remove Cover

Deja el álbum sin portada (HU-20, RN-24).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getCoverApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.removeCoverApiV1AlbumsAlbumIdCoverDelete(albumId);
} on DioException catch (e) {
    print('Exception when calling CoverApi->removeCoverApiV1AlbumsAlbumIdCoverDelete: $e\n');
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

# **setCoverPhotoApiV1AlbumsAlbumIdCoverPut**
> AlbumResponse setCoverPhotoApiV1AlbumsAlbumIdCoverPut(albumId, setCoverRequest)

Set Cover Photo

Una foto del álbum como portada (HU-20, RN-23).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getCoverApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final SetCoverRequest setCoverRequest = ; // SetCoverRequest | 

try {
    final response = api.setCoverPhotoApiV1AlbumsAlbumIdCoverPut(albumId, setCoverRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CoverApi->setCoverPhotoApiV1AlbumsAlbumIdCoverPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **setCoverRequest** | [**SetCoverRequest**](SetCoverRequest.md)|  | 

### Return type

[**AlbumResponse**](AlbumResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **uploadCoverApiV1AlbumsAlbumIdCoverUploadPut**
> AlbumResponse uploadCoverApiV1AlbumsAlbumIdCoverUploadPut(albumId, file)

Upload Cover

Una imagen subida como portada; no entra a las fotos (HU-20, D98 P3).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getCoverApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final MultipartFile file = BINARY_DATA_HERE; // MultipartFile | JPEG, PNG o WebP de hasta 5 MB

try {
    final response = api.uploadCoverApiV1AlbumsAlbumIdCoverUploadPut(albumId, file);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CoverApi->uploadCoverApiV1AlbumsAlbumIdCoverUploadPut: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **file** | **MultipartFile**| JPEG, PNG o WebP de hasta 5 MB | 

### Return type

[**AlbumResponse**](AlbumResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: multipart/form-data
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


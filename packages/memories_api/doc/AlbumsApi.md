# memories_api.api.AlbumsApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptInvitationApiV1AlbumsInvitationsAcceptPost**](AlbumsApi.md#acceptinvitationapiv1albumsinvitationsacceptpost) | **POST** /api/v1/albums/invitations/accept | Accept Invitation
[**addAlbumTagApiV1AlbumsAlbumIdTagsPost**](AlbumsApi.md#addalbumtagapiv1albumsalbumidtagspost) | **POST** /api/v1/albums/{album_id}/tags | Add Album Tag
[**changeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch**](AlbumsApi.md#changememberroleapiv1albumsalbumidmembersuseridpatch) | **PATCH** /api/v1/albums/{album_id}/members/{user_id} | Change Member Role
[**createAlbumApiV1AlbumsPost**](AlbumsApi.md#createalbumapiv1albumspost) | **POST** /api/v1/albums | Create Album
[**deleteAlbumApiV1AlbumsAlbumIdDelete**](AlbumsApi.md#deletealbumapiv1albumsalbumiddelete) | **DELETE** /api/v1/albums/{album_id} | Delete Album
[**getAlbumApiV1AlbumsAlbumIdGet**](AlbumsApi.md#getalbumapiv1albumsalbumidget) | **GET** /api/v1/albums/{album_id} | Get Album
[**inviteMemberApiV1AlbumsAlbumIdInvitationsPost**](AlbumsApi.md#invitememberapiv1albumsalbumidinvitationspost) | **POST** /api/v1/albums/{album_id}/invitations | Invite Member
[**leaveAlbumApiV1AlbumsAlbumIdMembersMeDelete**](AlbumsApi.md#leavealbumapiv1albumsalbumidmembersmedelete) | **DELETE** /api/v1/albums/{album_id}/members/me | Leave Album
[**listInvitationsApiV1AlbumsAlbumIdInvitationsGet**](AlbumsApi.md#listinvitationsapiv1albumsalbumidinvitationsget) | **GET** /api/v1/albums/{album_id}/invitations | List Invitations
[**listMembersApiV1AlbumsAlbumIdMembersGet**](AlbumsApi.md#listmembersapiv1albumsalbumidmembersget) | **GET** /api/v1/albums/{album_id}/members | List Members
[**listMyAlbumsApiV1AlbumsGet**](AlbumsApi.md#listmyalbumsapiv1albumsget) | **GET** /api/v1/albums | List My Albums
[**previewInvitationApiV1AlbumsInvitationsPreviewPost**](AlbumsApi.md#previewinvitationapiv1albumsinvitationspreviewpost) | **POST** /api/v1/albums/invitations/preview | Preview Invitation
[**removeAlbumTagApiV1AlbumsAlbumIdTagsNameDelete**](AlbumsApi.md#removealbumtagapiv1albumsalbumidtagsnamedelete) | **DELETE** /api/v1/albums/{album_id}/tags/{name} | Remove Album Tag
[**removeMemberApiV1AlbumsAlbumIdMembersUserIdDelete**](AlbumsApi.md#removememberapiv1albumsalbumidmembersuseriddelete) | **DELETE** /api/v1/albums/{album_id}/members/{user_id} | Remove Member
[**revokeInvitationApiV1AlbumsAlbumIdInvitationsInvitationIdDelete**](AlbumsApi.md#revokeinvitationapiv1albumsalbumidinvitationsinvitationiddelete) | **DELETE** /api/v1/albums/{album_id}/invitations/{invitation_id} | Revoke Invitation
[**updateAlbumApiV1AlbumsAlbumIdPatch**](AlbumsApi.md#updatealbumapiv1albumsalbumidpatch) | **PATCH** /api/v1/albums/{album_id} | Update Album


# **acceptInvitationApiV1AlbumsInvitationsAcceptPost**
> JoinedAlbumResponse acceptInvitationApiV1AlbumsInvitationsAcceptPost(invitationTokenRequest)

Accept Invitation

Entra al álbum con el rol de la invitación y avisa al dueño (HU-12).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final InvitationTokenRequest invitationTokenRequest = ; // InvitationTokenRequest | 

try {
    final response = api.acceptInvitationApiV1AlbumsInvitationsAcceptPost(invitationTokenRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->acceptInvitationApiV1AlbumsInvitationsAcceptPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **invitationTokenRequest** | [**InvitationTokenRequest**](InvitationTokenRequest.md)|  | 

### Return type

[**JoinedAlbumResponse**](JoinedAlbumResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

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

# **changeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch**
> MemberResponse changeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch(albumId, userId, memberRoleRequest)

Change Member Role

Cambia el rol de un miembro entre editor y lector; solo el dueño (HU-14, RN-69).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final MemberRoleRequest memberRoleRequest = ; // MemberRoleRequest | 

try {
    final response = api.changeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch(albumId, userId, memberRoleRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->changeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **userId** | **String**|  | 
 **memberRoleRequest** | [**MemberRoleRequest**](MemberRoleRequest.md)|  | 

### Return type

[**MemberResponse**](MemberResponse.md)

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

# **inviteMemberApiV1AlbumsAlbumIdInvitationsPost**
> InvitationResponse inviteMemberApiV1AlbumsAlbumIdInvitationsPost(albumId, inviteRequest)

Invite Member

Invita por correo como editor o lector; solo el dueño (HU-10, RN-28). Si ese correo ya tenía una pendiente, la anula (RN-77).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final InviteRequest inviteRequest = ; // InviteRequest | 

try {
    final response = api.inviteMemberApiV1AlbumsAlbumIdInvitationsPost(albumId, inviteRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->inviteMemberApiV1AlbumsAlbumIdInvitationsPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **inviteRequest** | [**InviteRequest**](InviteRequest.md)|  | 

### Return type

[**InvitationResponse**](InvitationResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **leaveAlbumApiV1AlbumsAlbumIdMembersMeDelete**
> leaveAlbumApiV1AlbumsAlbumIdMembersMeDelete(albumId)

Leave Album

Sale del álbum un editor o lector; lo que subió se queda y el dueño recibe un correo (HU-16, RN-70).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.leaveAlbumApiV1AlbumsAlbumIdMembersMeDelete(albumId);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->leaveAlbumApiV1AlbumsAlbumIdMembersMeDelete: $e\n');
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

# **listInvitationsApiV1AlbumsAlbumIdInvitationsGet**
> InvitationListResponse listInvitationsApiV1AlbumsAlbumIdInvitationsGet(albumId)

List Invitations

Las invitaciones pendientes; solo el dueño (HU-11, RN-78).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.listInvitationsApiV1AlbumsAlbumIdInvitationsGet(albumId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->listInvitationsApiV1AlbumsAlbumIdInvitationsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 

### Return type

[**InvitationListResponse**](InvitationListResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMembersApiV1AlbumsAlbumIdMembersGet**
> MemberListResponse listMembersApiV1AlbumsAlbumIdMembersGet(albumId)

List Members

Quiénes están en el álbum, sin correos; cualquier miembro (HU-13, RN-78).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final response = api.listMembersApiV1AlbumsAlbumIdMembersGet(albumId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->listMembersApiV1AlbumsAlbumIdMembersGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 

### Return type

[**MemberListResponse**](MemberListResponse.md)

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

# **previewInvitationApiV1AlbumsInvitationsPreviewPost**
> InvitationPreviewResponse previewInvitationApiV1AlbumsInvitationsPreviewPost(invitationTokenRequest)

Preview Invitation

Muestra a qué álbum invita el enlace, quién y con qué rol (HU-12).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final InvitationTokenRequest invitationTokenRequest = ; // InvitationTokenRequest | 

try {
    final response = api.previewInvitationApiV1AlbumsInvitationsPreviewPost(invitationTokenRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->previewInvitationApiV1AlbumsInvitationsPreviewPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **invitationTokenRequest** | [**InvitationTokenRequest**](InvitationTokenRequest.md)|  | 

### Return type

[**InvitationPreviewResponse**](InvitationPreviewResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: application/json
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

# **removeMemberApiV1AlbumsAlbumIdMembersUserIdDelete**
> removeMemberApiV1AlbumsAlbumIdMembersUserIdDelete(albumId, userId)

Remove Member

Saca a un miembro; pierde todo acceso y lo que subió se queda. Si ya no era miembro, 204 igual (HU-15, RN-27).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.removeMemberApiV1AlbumsAlbumIdMembersUserIdDelete(albumId, userId);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->removeMemberApiV1AlbumsAlbumIdMembersUserIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **userId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeInvitationApiV1AlbumsAlbumIdInvitationsInvitationIdDelete**
> revokeInvitationApiV1AlbumsAlbumIdInvitationsInvitationIdDelete(albumId, invitationId)

Revoke Invitation

Anula una invitación; si ya no estaba pendiente, 204 igual (HU-11).

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAlbumsApi();
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final String invitationId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.revokeInvitationApiV1AlbumsAlbumIdInvitationsInvitationIdDelete(albumId, invitationId);
} on DioException catch (e) {
    print('Exception when calling AlbumsApi->revokeInvitationApiV1AlbumsAlbumIdInvitationsInvitationIdDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **albumId** | **String**|  | 
 **invitationId** | **String**|  | 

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


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:memories_api/src/date_serializer.dart';
import 'package:memories_api/src/model/date.dart';

import 'package:memories_api/src/model/account_page_response.dart';
import 'package:memories_api/src/model/account_response.dart';
import 'package:memories_api/src/model/account_status.dart';
import 'package:memories_api/src/model/add_tag_request.dart';
import 'package:memories_api/src/model/album_list_item_response.dart';
import 'package:memories_api/src/model/album_owner_response.dart';
import 'package:memories_api/src/model/album_page_response.dart';
import 'package:memories_api/src/model/album_response.dart';
import 'package:memories_api/src/model/album_role.dart';
import 'package:memories_api/src/model/album_tags_response.dart';
import 'package:memories_api/src/model/arrange_photos_request.dart';
import 'package:memories_api/src/model/arrange_texts_request.dart';
import 'package:memories_api/src/model/base_category.dart';
import 'package:memories_api/src/model/change_password_request.dart';
import 'package:memories_api/src/model/change_username_request.dart';
import 'package:memories_api/src/model/client_platform.dart';
import 'package:memories_api/src/model/create_album_request.dart';
import 'package:memories_api/src/model/current_password_request.dart';
import 'package:memories_api/src/model/description_author_response.dart';
import 'package:memories_api/src/model/description_page_response.dart';
import 'package:memories_api/src/model/description_request.dart';
import 'package:memories_api/src/model/description_response.dart';
import 'package:memories_api/src/model/error_response.dart';
import 'package:memories_api/src/model/field_error.dart';
import 'package:memories_api/src/model/forgot_password_request.dart';
import 'package:memories_api/src/model/generate_memory_request.dart';
import 'package:memories_api/src/model/http_validation_error.dart';
import 'package:memories_api/src/model/health_response.dart';
import 'package:memories_api/src/model/invitation_list_response.dart';
import 'package:memories_api/src/model/invitation_preview_response.dart';
import 'package:memories_api/src/model/invitation_response.dart';
import 'package:memories_api/src/model/invitation_token_request.dart';
import 'package:memories_api/src/model/invite_request.dart';
import 'package:memories_api/src/model/inviter_response.dart';
import 'package:memories_api/src/model/joined_album_response.dart';
import 'package:memories_api/src/model/location_inner.dart';
import 'package:memories_api/src/model/location_request.dart';
import 'package:memories_api/src/model/location_response.dart';
import 'package:memories_api/src/model/login_request.dart';
import 'package:memories_api/src/model/member_list_response.dart';
import 'package:memories_api/src/model/member_response.dart';
import 'package:memories_api/src/model/member_role_request.dart';
import 'package:memories_api/src/model/memory_creator_response.dart';
import 'package:memories_api/src/model/memory_item_request.dart';
import 'package:memories_api/src/model/memory_output.dart';
import 'package:memories_api/src/model/memory_page_response.dart';
import 'package:memories_api/src/model/memory_response.dart';
import 'package:memories_api/src/model/memory_status.dart';
import 'package:memories_api/src/model/photo_page_response.dart';
import 'package:memories_api/src/model/photo_response.dart';
import 'package:memories_api/src/model/photo_uploader_response.dart';
import 'package:memories_api/src/model/place_list_response.dart';
import 'package:memories_api/src/model/place_response.dart';
import 'package:memories_api/src/model/privacy_policy_response.dart';
import 'package:memories_api/src/model/profile_response.dart';
import 'package:memories_api/src/model/refresh_token_request.dart';
import 'package:memories_api/src/model/register_request.dart';
import 'package:memories_api/src/model/resend_verification_request.dart';
import 'package:memories_api/src/model/reset_password_request.dart';
import 'package:memories_api/src/model/response422_add_album_tag_api_v1_albums_album_id_tags_post.dart';
import 'package:memories_api/src/model/response422_arrange_photos_api_v1_albums_album_id_photos_order_put.dart';
import 'package:memories_api/src/model/response422_arrange_texts_api_v1_albums_album_id_descriptions_order_put.dart';
import 'package:memories_api/src/model/response422_change_description_api_v1_albums_album_id_descriptions_description_id_patch.dart';
import 'package:memories_api/src/model/response422_change_member_role_api_v1_albums_album_id_members_user_id_patch.dart';
import 'package:memories_api/src/model/response422_create_album_api_v1_albums_post.dart';
import 'package:memories_api/src/model/response422_generate_memory_api_v1_albums_album_id_memories_post.dart';
import 'package:memories_api/src/model/response422_invite_member_api_v1_albums_album_id_invitations_post.dart';
import 'package:memories_api/src/model/response422_remove_album_tag_api_v1_albums_album_id_tags_name_delete.dart';
import 'package:memories_api/src/model/response422_set_photo_description_api_v1_albums_album_id_photos_photo_id_description_put.dart';
import 'package:memories_api/src/model/response422_update_album_api_v1_albums_album_id_patch.dart';
import 'package:memories_api/src/model/response422_update_photo_api_v1_albums_album_id_photos_photo_id_patch.dart';
import 'package:memories_api/src/model/response422_upload_photo_api_v1_albums_album_id_photos_post.dart';
import 'package:memories_api/src/model/response422_write_description_api_v1_albums_album_id_descriptions_post.dart';
import 'package:memories_api/src/model/set_cover_request.dart';
import 'package:memories_api/src/model/tag_response.dart';
import 'package:memories_api/src/model/token_response.dart';
import 'package:memories_api/src/model/update_album_request.dart';
import 'package:memories_api/src/model/update_photo_request.dart';
import 'package:memories_api/src/model/update_profile_request.dart';
import 'package:memories_api/src/model/user_response.dart';
import 'package:memories_api/src/model/validation_error.dart';
import 'package:memories_api/src/model/validation_error_response.dart';
import 'package:memories_api/src/model/verify_email_request.dart';

part 'serializers.g.dart';

@SerializersFor([
  AccountPageResponse,
  AccountResponse,
  AccountStatus,
  AddTagRequest,
  AlbumListItemResponse,
  AlbumOwnerResponse,
  AlbumPageResponse,
  AlbumResponse,
  AlbumRole,
  AlbumTagsResponse,
  ArrangePhotosRequest,
  ArrangeTextsRequest,
  BaseCategory,
  ChangePasswordRequest,
  ChangeUsernameRequest,
  ClientPlatform,
  CreateAlbumRequest,
  CurrentPasswordRequest,
  DescriptionAuthorResponse,
  DescriptionPageResponse,
  DescriptionRequest,
  DescriptionResponse,
  ErrorResponse,
  FieldError,
  ForgotPasswordRequest,
  GenerateMemoryRequest,
  HTTPValidationError,
  HealthResponse,
  InvitationListResponse,
  InvitationPreviewResponse,
  InvitationResponse,
  InvitationTokenRequest,
  InviteRequest,
  InviterResponse,
  JoinedAlbumResponse,
  LocationInner,
  LocationRequest,
  LocationResponse,
  LoginRequest,
  MemberListResponse,
  MemberResponse,
  MemberRoleRequest,
  MemoryCreatorResponse,
  MemoryItemRequest,
  MemoryOutput,
  MemoryPageResponse,
  MemoryResponse,
  MemoryStatus,
  PhotoPageResponse,
  PhotoResponse,
  PhotoUploaderResponse,
  PlaceListResponse,
  PlaceResponse,
  PrivacyPolicyResponse,
  ProfileResponse,
  RefreshTokenRequest,
  RegisterRequest,
  ResendVerificationRequest,
  ResetPasswordRequest,
  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost,
  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut,
  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut,
  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch,
  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch,
  Response422CreateAlbumApiV1AlbumsPost,
  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost,
  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost,
  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete,
  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut,
  Response422UpdateAlbumApiV1AlbumsAlbumIdPatch,
  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch,
  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost,
  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost,
  SetCoverRequest,
  TagResponse,
  TokenResponse,
  UpdateAlbumRequest,
  UpdatePhotoRequest,
  UpdateProfileRequest,
  UserResponse,
  ValidationError,
  ValidationErrorResponse,
  VerifyEmailRequest,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(TagResponse)]),
        () => ListBuilder<TagResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(PlaceResponse)]),
        () => ListBuilder<PlaceResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(InvitationResponse)]),
        () => ListBuilder<InvitationResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(PhotoResponse)]),
        () => ListBuilder<PhotoResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(FieldError)]),
        () => ListBuilder<FieldError>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MemberResponse)]),
        () => ListBuilder<MemberResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AlbumListItemResponse)]),
        () => ListBuilder<AlbumListItemResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MemoryResponse)]),
        () => ListBuilder<MemoryResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AccountResponse)]),
        () => ListBuilder<AccountResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(DescriptionResponse)]),
        () => ListBuilder<DescriptionResponse>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(LocationInner)]),
        () => ListBuilder<LocationInner>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MemoryItemRequest)]),
        () => ListBuilder<MemoryItemRequest>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ValidationError)]),
        () => ListBuilder<ValidationError>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(String)]),
        () => ListBuilder<String>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer()))
    .build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();

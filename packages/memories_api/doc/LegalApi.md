# memories_api.api.LegalApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getPrivacyPolicyApiV1LegalPrivacyPolicyGet**](LegalApi.md#getprivacypolicyapiv1legalprivacypolicyget) | **GET** /api/v1/legal/privacy-policy | Get Privacy Policy


# **getPrivacyPolicyApiV1LegalPrivacyPolicyGet**
> PrivacyPolicyResponse getPrivacyPolicyApiV1LegalPrivacyPolicyGet()

Get Privacy Policy

Versión y texto (Markdown sencillo) de la política vigente. Pública.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getLegalApi();

try {
    final response = api.getPrivacyPolicyApiV1LegalPrivacyPolicyGet();
    print(response);
} on DioException catch (e) {
    print('Exception when calling LegalApi->getPrivacyPolicyApiV1LegalPrivacyPolicyGet: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**PrivacyPolicyResponse**](PrivacyPolicyResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


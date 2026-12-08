# memories_api.api.AdminApi

## Load the API package
```dart
import 'package:memories_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**liftSuspensionApiV1AdminAccountsAccountIdUnsuspendPost**](AdminApi.md#liftsuspensionapiv1adminaccountsaccountidunsuspendpost) | **POST** /api/v1/admin/accounts/{account_id}/unsuspend | Lift Suspension
[**listAccountsApiV1AdminAccountsGet**](AdminApi.md#listaccountsapiv1adminaccountsget) | **GET** /api/v1/admin/accounts | List Accounts
[**suspendAccountApiV1AdminAccountsAccountIdSuspendPost**](AdminApi.md#suspendaccountapiv1adminaccountsaccountidsuspendpost) | **POST** /api/v1/admin/accounts/{account_id}/suspend | Suspend Account


# **liftSuspensionApiV1AdminAccountsAccountIdUnsuspendPost**
> liftSuspensionApiV1AdminAccountsAccountIdUnsuspendPost(accountId)

Lift Suspension

Levanta la suspensión, sin correo (RN-16).  Si no estaba suspendida, no hace nada.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAdminApi();
final String accountId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.liftSuspensionApiV1AdminAccountsAccountIdUnsuspendPost(accountId);
} on DioException catch (e) {
    print('Exception when calling AdminApi->liftSuspensionApiV1AdminAccountsAccountIdUnsuspendPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **accountId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAccountsApiV1AdminAccountsGet**
> AccountPageResponse listAccountsApiV1AdminAccountsGet(q, limit, cursor, status, superuser)

List Accounts

Cuentas de la más nueva a la más antigua. Sin datos de álbumes ni fotos.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAdminApi();
final String q = q_example; // String | Comienzo del usuario o del correo.
final int limit = 56; // int | 
final String cursor = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | next_cursor de la página anterior.
final AccountStatus status = ; // AccountStatus | Solo las cuentas en este estado.
final bool superuser = true; // bool | true: solo superusuarios; false: solo cuentas normales.

try {
    final response = api.listAccountsApiV1AdminAccountsGet(q, limit, cursor, status, superuser);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AdminApi->listAccountsApiV1AdminAccountsGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**| Comienzo del usuario o del correo. | [optional] 
 **limit** | **int**|  | [optional] [default to 20]
 **cursor** | **String**| next_cursor de la página anterior. | [optional] 
 **status** | [**AccountStatus**](.md)| Solo las cuentas en este estado. | [optional] 
 **superuser** | **bool**| true: solo superusuarios; false: solo cuentas normales. | [optional] 

### Return type

[**AccountPageResponse**](AccountPageResponse.md)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **suspendAccountApiV1AdminAccountsAccountIdSuspendPost**
> suspendAccountApiV1AdminAccountsAccountIdSuspendPost(accountId)

Suspend Account

Suspende la cuenta, cierra sus sesiones y le avisa por correo (RN-16, RN-17).  Si ya estaba suspendida, no hace nada.

### Example
```dart
import 'package:memories_api/api.dart';

final api = MemoriesApi().getAdminApi();
final String accountId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.suspendAccountApiV1AdminAccountsAccountIdSuspendPost(accountId);
} on DioException catch (e) {
    print('Exception when calling AdminApi->suspendAccountApiV1AdminAccountsAccountIdSuspendPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **accountId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[HTTPBearer](../README.md#HTTPBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


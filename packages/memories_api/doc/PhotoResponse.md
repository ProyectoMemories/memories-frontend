# memories_api.model.PhotoResponse

## Load the model package
```dart
import 'package:memories_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**takenOn** | [**Date**](Date.md) | Fecha de la foto; si day_known es false, el día es 1 (RN-62). | 
**dayKnown** | **bool** | Si se conoce el día (RN-81). | 
**widthPx** | **int** |  | 
**heightPx** | **int** |  | 
**uploadedBy** | [**PhotoUploaderResponse**](PhotoUploaderResponse.md) | null si la cuenta ya no existe (RN-15). | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**location** | [**LocationResponse**](LocationResponse.md) | null si la foto no tiene lugar (HU-23). | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



# memories_api.model.PhotoResponse

## Load the model package
```dart
import 'package:memories_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**takenOn** | [**Date**](Date.md) | Fecha de la foto. Con date_precision year es el 1 de enero; con month, el día 1 (RN-62, RN-85). | 
**datePrecision** | **String** | Qué se conoce de la fecha: el año, mes y año, o el día (RN-85). | 
**widthPx** | **int** |  | 
**heightPx** | **int** |  | 
**uploadedBy** | [**PhotoUploaderResponse**](PhotoUploaderResponse.md) | null si la cuenta ya no existe (RN-15). | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**location** | [**LocationResponse**](LocationResponse.md) | null si la foto no tiene lugar (HU-23). | 
**description** | [**DescriptionResponse**](DescriptionResponse.md) | Su texto (A5, HU-37); null si no tiene. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



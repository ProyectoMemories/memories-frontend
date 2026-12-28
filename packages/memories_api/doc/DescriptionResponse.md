# memories_api.model.DescriptionResponse

## Load the model package
```dart
import 'package:memories_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**photoId** | **String** | La foto de este texto; null si es suelto (D34). | 
**text** | **String** | De 1 a 2000 caracteres (RN-36). | 
**writtenBy** | [**DescriptionAuthorResponse**](DescriptionAuthorResponse.md) | null si la cuenta ya no existe (RN-15): la app muestra \"Escrito por una cuenta eliminada\". | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**updatedAt** | [**DateTime**](DateTime.md) |  | 
**canChange** | **bool** | Si tú puedes cambiarlo: en uno suelto, si lo escribiste (RN-90); en el de una foto, si puedes ponerle otro texto con PUT (RN-91). | 
**canDelete** | **bool** | Si tú puedes borrarlo: su autor o el dueño (RN-54). | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



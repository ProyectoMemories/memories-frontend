# memories_api.model.AlbumListItemResponse

## Load the model package
```dart
import 'package:memories_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**name** | **String** |  | 
**baseCategory** | [**BaseCategory**](BaseCategory.md) | Una de las 8 base; null si la categoría es propia (RN-63). | 
**customCategory** | **String** | Categoría propia de este álbum; null si es una base. | 
**description** | **String** |  | 
**dateStart** | [**Date**](Date.md) | Fecha única o inicio del rango. | 
**dateEnd** | [**Date**](Date.md) | Fin del rango; null si es fecha única. | 
**role** | [**AlbumRole**](AlbumRole.md) | Tu rol en el álbum (RN-03). | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**updatedAt** | [**DateTime**](DateTime.md) |  | 
**owner** | [**AlbumOwnerResponse**](AlbumOwnerResponse.md) | En los tuyos eres tú; la app lo muestra en los compartidos. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



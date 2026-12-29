# memories_api.model.AlbumResponse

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
**cover** | **String** | Portada: una foto del álbum, una imagen subida o null (RN-23, RN-24). Los bytes salen de GET /albums/{id}/cover. | 
**coverPhotoId** | **String** | La foto de portada, cuando cover es 'photo'. | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**updatedAt** | [**DateTime**](DateTime.md) |  | 
**tags** | [**BuiltList&lt;TagResponse&gt;**](TagResponse.md) |  | 
**standaloneDescriptionCount** | **int** | Cuántos textos sueltos tiene (A5, P4): \"3 TEXTOS SUELTOS\". | 
**memoryCount** | **int** | Cuántos recuerdos tiene, sin contar los fallidos (M1, P6). | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



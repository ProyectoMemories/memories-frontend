# memories_api.model.MemoryResponse

## Load the model package
```dart
import 'package:memories_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**title** | **String** | De 1 a 100 caracteres (RN-36). | 
**outputType** | [**MemoryOutput**](MemoryOutput.md) | collage si son solo fotos; book si hay algún texto (RN-57). | 
**status** | [**MemoryStatus**](MemoryStatus.md) | generating mientras se arma; ready con sus páginas; failed si no se pudo armar (o si lleva más de 10 minutos generándose, P1). | 
**generatedAt** | [**DateTime**](DateTime.md) |  | 
**createdBy** | [**MemoryCreatorResponse**](MemoryCreatorResponse.md) | null si la cuenta ya no existe (RN-15). | 
**pageCount** | **int** | 0 mientras se genera o si falló. | 
**photoCount** | **int** | Para la tarjeta: \"3 fotos · 3 textos\". | 
**textCount** | **int** |  | 
**canDelete** | **bool** | Si tú puedes borrarlo: el dueño, o el editor que lo generó (RN-33). | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)



/// Public API of the catalog feature. Other features may import ONLY this file.
// export only interfaces, value types and events — never data/ or presentation/ internals.

export 'domain/entities/category.dart';
export 'domain/entities/price_list.dart';
export 'domain/entities/product.dart';
export 'domain/entities/product_barcode.dart';
export 'domain/entities/unit_definition.dart';
export 'domain/repositories/category_repository.dart';
export 'domain/repositories/price_list_repository.dart';
export 'domain/repositories/product_barcode_repository.dart';
export 'domain/repositories/product_repository.dart';
export 'domain/repositories/unit_definition_repository.dart';
export 'domain/usecases/convert_quantity.dart';
export 'domain/usecases/create_product.dart';
export 'domain/usecases/search_products.dart';
export 'domain/usecases/set_price.dart';
export 'domain/usecases/update_product.dart';

import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// Produces the canonical key used to identify opening names in Scalachess.
String openingNameKey(String name) => unorm
    .nfd(name)
    .replaceAll(RegExp('[\u0300-\u036f]'), '')
    .replaceAll(RegExp(r'\s+'), '_')
    .replaceAll(RegExp(r'[^\w-]+'), '');

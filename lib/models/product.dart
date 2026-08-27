import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String nombre;
  final String categoria;
  final double precioVenta;
  final double precioAlquiler;
  final int stock;
  final String icono;
  final String descripcion;
  final String tipo; // 'consumible' o 'herramienta'

  Product({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precioVenta,
    required this.precioAlquiler,
    required this.stock,
    required this.icono,
    required this.descripcion,
    required this.tipo,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      categoria: data['categoria'] ?? 'Sin categoría',
      precioVenta: (data['precioVenta'] ?? 0).toDouble(),
      precioAlquiler: (data['precioAlquiler'] ?? 0).toDouble(),
      stock: data['stock'] ?? 0,
      icono: data['icono'] ?? '📦',
      descripcion: data['descripcion'] ?? '',
      tipo: data['tipo'] ?? 'consumible',
    );
  }
}

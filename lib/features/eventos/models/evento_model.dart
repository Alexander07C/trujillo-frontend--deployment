class EventoModel {
  final int? id;
  final String titulo;
  final String descripcion;
  final String lugar;
  final String fecha;
  final String categoria;
  final String tipo;
  final bool esGratuito;
  final double precio;

  EventoModel({
    this.id,
    required this.titulo,
    required this.descripcion,
    required this.lugar,
    required this.fecha,
    required this.categoria,
    required this.tipo,
    required this.esGratuito,
    required this.precio,
  });

  factory EventoModel.fromJson(Map<String, dynamic> json) {
    return EventoModel(
      id: json['id'],
      titulo: json['titulo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      lugar: json['lugar'] ?? '',
      fecha: json['fecha'] ?? '',
      categoria: json['categoria'] ?? '',
      tipo: json['tipo'] ?? '',
      esGratuito: json['esGratuito'] ?? false,
      precio: (json['precio'] ?? 0).toDouble(),
    );
  }
}
/// Modelo que representa un salón (aula) de formación.
///
/// Coincide con la tabla `salones`:
/// ```sql
/// CREATE TABLE salones (
///   id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
///   nombre TEXT NOT NULL
/// );
/// ```
class Salon {
  final String id;
  final String nombre;

  const Salon({
    required this.id,
    required this.nombre,
  });

  factory Salon.fromJson(Map<String, dynamic> json) {
    return Salon(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
    };
  }

  @override
  bool operator ==(Object other) => other is Salon && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
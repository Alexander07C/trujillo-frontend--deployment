import 'package:flutter/material.dart';
import 'package:app_trujillo/core/theme/app_theme.dart';
import 'package:app_trujillo/core/router/app_router.dart';
import 'package:app_trujillo/features/eventos/screens/turismo_screen.dart';
import 'package:app_trujillo/features/auth/screens/perfil_screen.dart';
import 'package:app_trujillo/features/mapa/screens/mapa_screen.dart';
import 'package:app_trujillo/features/eventos/models/evento_model.dart';
import 'package:app_trujillo/features/eventos/services/evento_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _paginaActual = 0;
  String? _categoriaSeleccionada;

  List<EventoModel> _eventos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarEventos();
  }

  Future<void> _cargarEventos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final eventos = await EventoService.obtenerEventos();
      setState(() {
        _eventos = eventos;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _cargando = false;
        _error = 'No se pudo conectar al backend';
      });
      debugPrint('Error cargando eventos: $e');
    }
  }

  final List<Map<String, dynamic>> _categorias = [
    {'nombre': 'Todos', 'icono': '🎯', 'valor': null},
    {'nombre': 'Cultural', 'icono': '🎭', 'valor': 'cultural'},
    {'nombre': 'Danza', 'icono': '💃', 'valor': 'danza'},
    {'nombre': 'Teatro', 'icono': '🎬', 'valor': 'teatro'},
    {'nombre': 'Música', 'icono': '🎶', 'valor': 'musica'},
    {'nombre': 'Religioso', 'icono': '⛪', 'valor': 'religioso'},
    {'nombre': 'Gastronomía', 'icono': '🍽️', 'valor': 'gastronomia'},
  ];

  List<EventoModel> get _eventosFiltrados {
    if (_categoriaSeleccionada == null) return _eventos;
    return _eventos
        .where((e) => e.categoria == _categoriaSeleccionada)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondo,
      body: IndexedStack(
        index: _paginaActual,
        children: [
          _buildPaginaInicio(),
          const MapaScreen(),
          const TurismoScreen(),
          const PerfilScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _paginaActual,
        onDestinationSelected: (index) =>
            setState(() => _paginaActual = index),
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.primario.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppTheme.primario),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: AppTheme.primario),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_city_outlined),
            selectedIcon:
            Icon(Icons.location_city, color: AppTheme.primario),
            label: 'Turismo',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppTheme.primario),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  Widget _buildPaginaInicio() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 120,
          floating: true,
          snap: true,
          backgroundColor: AppTheme.primario,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              color: AppTheme.primario,
              padding: const EdgeInsets.fromLTRB(16, 45, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trujillo Cultural 🎭',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar eventos...',
                        hintStyle: TextStyle(fontSize: 13),
                        prefixIcon: Icon(Icons.search, size: 18),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _categorias.length,
              itemBuilder: (context, index) {
                final cat = _categorias[index];
                final seleccionado = _categoriaSeleccionada == cat['valor'];
                return GestureDetector(
                  onTap: () => setState(() {
                    _categoriaSeleccionada = cat['valor'];
                  }),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: seleccionado ? AppTheme.primario : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: seleccionado
                            ? AppTheme.primario
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(cat['icono'], style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text(
                          cat['nombre'],
                          style: TextStyle(
                            fontSize: 12,
                            color: seleccionado ? Colors.white : Colors.black87,
                            fontWeight: seleccionado
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'Eventos destacados',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        if (_cargando)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _cargarEventos,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primario),
                    child: const Text('Reintentar',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          )
        else if (_eventosFiltrados.isEmpty)
            const SliverFillRemaining(
              child: Center(child: Text('No hay eventos en esta categoría')),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final evento = _eventosFiltrados[index];
                    return _buildTarjetaEvento(evento);
                  },
                  childCount: _eventosFiltrados.length,
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildTarjetaEvento(EventoModel evento) {
    final colores = {
      'cultural': AppTheme.primario,
      'danza': const Color(0xFFAD1457),
      'teatro': const Color(0xFF4527A0),
      'musica': const Color(0xFF6A1B9A),
      'religioso': const Color(0xFF1565C0),
      'gastronomia': const Color(0xFFE65100),
    };
    final color = colores[evento.categoria] ?? AppTheme.primario;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRouter.detalle,
          arguments: evento.id ?? 1),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          evento.titulo,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          evento.esGratuito
                              ? 'Gratuito'
                              : 'S/ ${evento.precio}',
                          style: TextStyle(
                            color: color,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 12, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 1,
                        child: Text(
                          evento.fecha,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.location_on,
                          size: 12, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 1,
                        child: Text(
                          evento.lugar,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          evento.tipo.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios,
                          size: 12, color: Colors.grey.shade400),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
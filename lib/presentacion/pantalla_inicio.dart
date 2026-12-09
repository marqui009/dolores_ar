import 'package:flutter/material.dart';

import '../datos/fuentes_reales.dart';
import '../datos/fuentes_simuladas.dart';
import '../dominio/catalogo.dart';
import '../dominio/geo.dart';
import '../dominio/lugar.dart';
import '../dominio/pasaporte.dart';
import 'ar_viewmodel.dart';
import 'pantalla_ar.dart';
import 'pantalla_modelo3d.dart';

class PantallaInicio extends StatefulWidget {
  final Pasaporte pasaporte;

  const PantallaInicio({super.key, required this.pasaporte});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  Future<void> _irReal(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PantallaAr(
          crearVm: () => ArViewModel(
            posicion: PosicionGps(),
            brujula: BrujulaReal(),
            lugares: catalogoDolores,
            pasaporte: widget.pasaporte,
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _irDemo(BuildContext context) async {
    // Te "teletransporta" a la Plaza Principal para practicar en el salón.
    final brujula = BrujulaSimulada();
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PantallaAr(
          crearVm: () => ArViewModel(
            posicion: PosicionSimulada(const Coordenada(21.15600, -100.93175)),
            brujula: brujula,
            lugares: catalogoDolores,
            pasaporte: widget.pasaporte,
          ),
          controlesDemo: _DeslizadorRumbo(brujula: brujula),
        ),
      ),
    );
    brujula.cerrar();
    if (mounted) setState(() {});
  }

  void _mostrarPrivacidad(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Aviso de privacidad'),
        content: const Text(
          'Dolores AR usa tu ubicación y cámara únicamente mientras la app está abierta para mostrarte los lugares históricos cercanos.\n\n'
          'Todos los cálculos se realizan dentro de tu teléfono: tu ubicación nunca se envía ni se comparte con ningún servidor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _mostrarDetalleLugar(BuildContext context, Lugar l) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l.emoji} ${l.nombre}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(l.descripcion),
            const SizedBox(height: 12),
            Text('💡 ${l.datoCurioso}'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pasaporte = widget.pasaporte;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dolores AR'),
        actions: [
          IconButton(
            tooltip: 'Aviso de privacidad',
            onPressed: () => _mostrarPrivacidad(context),
            icon: const Icon(Icons.privacy_tip_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Descubre Dolores Hidalgo con realidad aumentada',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Apunta tu teléfono y mira qué lugares históricos te rodean.',
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.amber.shade50,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.health_and_safety_outlined, color: Colors.orange),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Mira a tu alrededor, cuida tu paso y no cruces la calle viendo el teléfono.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _irReal(context),
            icon: const Icon(Icons.explore),
            label: const Text('Explorar con GPS real'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _irDemo(context),
            icon: const Icon(Icons.school),
            label: const Text('Modo demo (salón de clases)'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const PantallaModelo3D(),
              ),
            ),
            icon: const Icon(Icons.view_in_ar),
            label: const Text('Modelo 3D en tu espacio'),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lugares del recorrido',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Sellos: ${pasaporte.total}/${catalogoDolores.length}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final l in catalogoDolores)
            ListTile(
              leading: Text(l.emoji, style: const TextStyle(fontSize: 26)),
              title: Text(l.nombre),
              subtitle: Text(
                l.descripcion,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Icon(
                pasaporte.visitado(l.id)
                    ? Icons.verified
                    : Icons.circle_outlined,
                color: pasaporte.visitado(l.id) ? Colors.green : null,
              ),
              onTap: () => _mostrarDetalleLugar(context, l),
            ),
        ],
      ),
    );
  }
}

class _DeslizadorRumbo extends StatefulWidget {
  final BrujulaSimulada brujula;

  const _DeslizadorRumbo({required this.brujula});

  @override
  State<_DeslizadorRumbo> createState() => _DeslizadorRumboState();
}

class _DeslizadorRumboState extends State<_DeslizadorRumbo> {
  double _grados = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Text('Gira:', style: TextStyle(color: Colors.white)),
          Expanded(
            child: Slider(
              min: 0,
              max: 359,
              value: _grados,
              onChanged: (g) {
                setState(() => _grados = g);
                widget.brujula.girar(g);
              },
            ),
          ),
          Text(
            '${_grados.round()}°',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

import 'package:evaluacion_sensorial/models/evaluacion.dart';
import 'package:evaluacion_sensorial/viewmodels/evaluacion_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PlatoEvaluarForm extends StatefulWidget {
  final int platoId;
  final VoidCallback? onSubmitted;

  const PlatoEvaluarForm({super.key, required this.platoId, this.onSubmitted});

  @override
  State<PlatoEvaluarForm> createState() => _PlatoEvaluarFormState();
}

class _PlatoEvaluarFormState extends State<PlatoEvaluarForm> {
  int olor = 5;
  int sabor = 5;
  int textura = 5;
  int apariencia = 5;
  bool sending = false;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EvaluacionViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        _buildStarRating('Olor', olor, (v) => setState(() => olor = v)),
        _buildStarRating('Sabor', sabor, (v) => setState(() => sabor = v)),
        _buildStarRating(
          'Textura',
          textura,
          (v) => setState(() => textura = v),
        ),
        _buildStarRating(
          'Apariencia',
          apariencia,
          (v) => setState(() => apariencia = v),
        ),
        const SizedBox(height: 24),
        if (vm.error != null)
          Text(
            vm.error!,
            style: const TextStyle(color: Colors.red, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: sending
              ? null
              : () async {
                  setState(() => sending = true);

                  final evaluacion = Evaluacion(
                    id: null,
                    platoId: widget.platoId,
                    olor: olor,
                    sabor: sabor,
                    textura: textura,
                    apariencia: apariencia,
                    createdAt: DateTime.now(),
                  );

                  await vm.createEvaluacion(evaluacion);

                  if (!context.mounted) return;

                  if (vm.error == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("¡Evaluación enviada!"),
                        backgroundColor: Colors.green,
                      ),
                    );
                    widget.onSubmitted?.call();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(vm.error!),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }

                  setState(() => sending = false);
                },
          icon: const Icon(Icons.send, color: Colors.deepOrange),
          label: sending
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.deepOrange,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Enviar evaluación',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.deepOrange, width: 2),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  /// Widget de estrellas (1 a 10)
  Widget _buildStarRating(String label, int value, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: $value',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 4,
          children: List.generate(10, (index) {
            final starIndex = index + 1;
            return IconButton(
              icon: Icon(
                Icons.star,
                color: starIndex <= value
                    ? Colors.deepOrange
                    : Colors.grey[400],
                size: 28,
              ),
              onPressed: () => onChanged(starIndex),
            );
          }),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

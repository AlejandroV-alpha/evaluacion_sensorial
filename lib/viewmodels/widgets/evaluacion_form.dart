import 'package:evaluacion_sensorial/models/evaluacion.dart';
import 'package:evaluacion_sensorial/viewmodels/evaluacion_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class PlatoEvaluarForm extends StatefulWidget {
  final int platoId;
  final VoidCallback? onSubmitted; // callback para cerrar o refrescar

  const PlatoEvaluarForm({super.key, required this.platoId, this.onSubmitted});

  @override
  State<PlatoEvaluarForm> createState() => _PlatoEvaluarFormState();
}

class _PlatoEvaluarFormState extends State<PlatoEvaluarForm> {
  double olor = 5;
  double sabor = 5;
  double textura = 5;
  double apariencia = 5;
  bool sending = false;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EvaluacionViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSlider('Olor', (v) => setState(() => olor = v), olor),
        _buildSlider('Sabor', (v) => setState(() => sabor = v), sabor),
        _buildSlider('Textura', (v) => setState(() => textura = v), textura),
        _buildSlider('Apariencia', (v) => setState(() => apariencia = v), apariencia),
        const SizedBox(height: 24),
        if (vm.error != null)
          Text(vm.error!,
              style: const TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: sending
              ? null
              : () async {
                  setState(() => sending = true);

                  final evaluacion = Evaluacion(
                    id: null,
                    platoId: widget.platoId,
                    olor: olor.toInt(),
                    sabor: sabor.toInt(),
                    textura: textura.toInt(),
                    apariencia: apariencia.toInt(),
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
          child: sending
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('Enviar evaluación'),
        ),
      ],
    );
  }

  Widget _buildSlider(String label, Function(double) onChanged, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toInt()}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Slider(
          min: 1,
          max: 10,
          divisions: 9,
          label: value.toInt().toString(),
          value: value,
          onChanged: onChanged,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
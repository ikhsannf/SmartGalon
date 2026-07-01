import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_colors.dart';
import '../providers/galon_provider.dart';

class ControlScreen extends ConsumerStatefulWidget {
  const ControlScreen({super.key});

  @override
  ConsumerState<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends ConsumerState<ControlScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _thresholdController;
  late TextEditingController _beratPenuhController;
  late TextEditingController _beratKosongController;

  @override
  void initState() {
    super.initState();
    _thresholdController = TextEditingController();
    _beratPenuhController = TextEditingController();
    _beratKosongController = TextEditingController();
    
    // Fill in initial values once data is available in post frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final galonData = ref.read(galonStreamProvider).value;
      final controlData = ref.read(controlStreamProvider).value;

      if (galonData != null) {
        _beratPenuhController.text = galonData.beratPenuhKg.toStringAsFixed(1);
        _beratKosongController.text = galonData.beratKosongKg.toStringAsFixed(1);
      }
      if (controlData != null) {
        _thresholdController.text = controlData.thresholdKg.toStringAsFixed(1);
      }
    });
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    _beratPenuhController.dispose();
    _beratKosongController.dispose();
    super.dispose();
  }

  // Execute tare trigger command
  void _onTarePressed() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Kalibrasi Tare',
      desc: 'Pastikan galon kosong atau dispenser dilepas sebelum melakukan Tare. Lanjutkan?',
      btnCancelOnPress: () {},
      btnOkOnPress: () async {
        try {
          await ref.read(firebaseServiceProvider).triggerTare();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Perintah Tare berhasil dikirim ke alat.')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal mengirim perintah: $e'),
                backgroundColor: AppColors.critical,
              ),
            );
          }
        }
      },
      dialogBackgroundColor: AppColors.surface,
      titleTextStyle: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.bold, fontSize: 18),
      descTextStyle: const TextStyle(color: AppColors.muted),
      btnOkColor: AppColors.normal,
      btnCancelColor: AppColors.muted,
    ).show();
  }

  // Save settings (threshold + gallon configuration)
  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final threshold = double.parse(_thresholdController.text);
    final beratPenuh = double.parse(_beratPenuhController.text);
    final beratKosong = double.parse(_beratKosongController.text);

    if (threshold >= (beratPenuh - beratKosong)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Batas kritis tidak boleh melebihi kapasitas bersih air galon!'),
          backgroundColor: AppColors.critical,
        ),
      );
      return;
    }

    try {
      final fb = ref.read(firebaseServiceProvider);
      await fb.setThreshold(threshold);
      await fb.setGallonWeights(beratPenuh: beratPenuh, beratKosong: beratKosong);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengaturan berhasil disimpan ke Firebase.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e'),
            backgroundColor: AppColors.critical,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final galonAsync = ref.watch(galonStreamProvider);
    final controlAsync = ref.watch(controlStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kontrol Panel', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: galonAsync.when(
        data: (galon) {
          return controlAsync.when(
            data: (control) {
              final isTareLoading = control.tareTrigger;
              final lastTareText = galon.lastTareTime != null
                  ? DateFormat('dd MMM yyyy, HH:mm').format(galon.lastTareTime!)
                  : 'Belum pernah di-tare';

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card 1: Calibration / Tare
                        Text(
                          'Kalibrasi & Sensor',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.normal,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Proses ini menetapkan berat nol sensor ketika timbangan kosong.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Tare terakhir: $lastTareText',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.muted,
                                        fontSize: 12,
                                      ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: isTareLoading ? null : _onTarePressed,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isTareLoading
                                        ? AppColors.surfaceRaised
                                        : AppColors.surfaceRaised,
                                    foregroundColor: AppColors.ink,
                                    side: const BorderSide(color: AppColors.muted, width: 1),
                                  ),
                                  child: isTareLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation(AppColors.ink),
                                          ),
                                        )
                                      : const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.scale_rounded, size: 18),
                                            SizedBox(width: 8),
                                            Text('Kalibrasi Nol (Tare)'),
                                          ],
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Card 2: Configuration settings
                        Text(
                          'Pengaturan Galon & Alarm',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.normal,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Switch Mute
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Mute Alarm Perangkat',
                                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Bungkam buzzer/LED lokal di alat IoT',
                                            style: Theme.of(context).textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: control.mute,
                                      onChanged: (val) {
                                        ref.read(firebaseServiceProvider).setMute(val);
                                      },
                                    ),
                                  ],
                                ),
                                const Divider(height: 32, color: AppColors.surfaceRaised),

                                // Input Threshold
                                Text(
                                  'Ambang Batas Alarm Kritis (kg)',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Ponsel akan berbunyi keras jika sisa air di bawah nilai ini.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _thresholdController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: const InputDecoration(
                                    labelText: 'Batas Kritis (kg)',
                                    hintText: 'Contoh: 1.5',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Wajib diisi';
                                    }
                                    final val = double.tryParse(value);
                                    if (val == null || val <= 0) {
                                      return 'Masukkan angka positif yang valid';
                                    }
                                    return null;
                                  },
                                ),
                                const Divider(height: 32, color: AppColors.surfaceRaised),

                                // Dynamic Gallon Config
                                Text(
                                  'Konfigurasi Berat Galon',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Sesuaikan berat acuan galon yang digunakan untuk kalibrasi persentase.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _beratPenuhController,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(
                                          labelText: 'Penuh (kg)',
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Wajib diisi';
                                          }
                                          final val = double.tryParse(value);
                                          if (val == null || val <= 0) {
                                            return 'Harus > 0';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _beratKosongController,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(
                                          labelText: 'Kosong (kg)',
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Wajib diisi';
                                          }
                                          final val = double.tryParse(value);
                                          if (val == null || val < 0) {
                                            return 'Harus ≥ 0';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        
                        // Save Button
                        ElevatedButton(
                          onPressed: _saveSettings,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_rounded),
                              SizedBox(width: 8),
                              Text('Simpan Pengaturan'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Gagal memuat status kontrol: $err')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Gagal memuat data galon: $err')),
      ),
    );
  }
}

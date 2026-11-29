import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/patient_summary.dart';
import '../../services/api_service.dart';
import '../records/patient_record_view.dart';

/// Patients who have booked this doctor (US-14, FR-12): search by patient ID, name
/// or phone and open the full record, where visits are added.
class DoctorPatientsPage extends StatefulWidget {
  const DoctorPatientsPage({super.key});

  @override
  State<DoctorPatientsPage> createState() => _DoctorPatientsPageState();
}

class _DoctorPatientsPageState extends State<DoctorPatientsPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  late Future<List<PatientSummary>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<List<PatientSummary>> _load() =>
      context.read<ApiService>().searchMyPatients(_search.text.trim());

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  /// Search shortly after typing stops, not on every key press.
  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  void _openRecord(PatientSummary p) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('${p.fullName} · ${p.patientCode}')),
          body: PatientRecordView(patientId: p.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _search,
                onChanged: _onSearchChanged,
                onSubmitted: (_) => _reload(),
                decoration: InputDecoration(
                  labelText: 'Search my patients',
                  hintText: 'Patient ID, name or phone number',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _search.clear();
                      _reload();
                    },
                  ),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<PatientSummary>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final patients = snapshot.data!;
                  if (patients.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _search.text.trim().isEmpty
                              ? 'No patients yet. A patient appears here '
                                    'once they book an appointment with you.'
                              : 'None of your patients match this search.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      _reload();
                      await _future;
                    },
                    child: ListView.separated(
                      itemCount: patients.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final p = patients[i];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(p.fullName[0].toUpperCase()),
                          ),
                          title: Text(p.fullName),
                          subtitle: Text('${p.patientCode} · ${p.shortInfo}'),
                          trailing: Icon(
                            Icons.chevron_right,
                            color: theme.colorScheme.outline,
                          ),
                          onTap: () => _openRecord(p),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

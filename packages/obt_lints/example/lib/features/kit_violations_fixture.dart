import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as material;

import '../shared/widgets/kit_fixture.dart';

typedef Btn = ElevatedButton;

// expect_lint: only_kit_pieces
class RawButton extends ElevatedButton {
  const RawButton({super.key, required super.onPressed, required super.child});
}

class RawView extends StatelessWidget {
  const RawView({super.key});

  @override
  Widget build(BuildContext context) => const Text('');
}

void noop() {}

void changed(Object? _) {}

List<Object> rawPieces() => [
  // expect_lint: only_kit_pieces
  ElevatedButton(onPressed: noop, child: const Text('')),
  // expect_lint: only_kit_pieces
  ElevatedButton.icon(onPressed: noop, label: const Text('')),
  // expect_lint: only_kit_pieces
  FilledButton(onPressed: noop, child: const Text('')),
  // expect_lint: only_kit_pieces
  FilledButton.icon(onPressed: noop, label: const Text('')),
  // expect_lint: only_kit_pieces
  FilledButton.tonalIcon(onPressed: noop, label: const Text('')),
  // expect_lint: only_kit_pieces
  TextButton(onPressed: noop, child: const Text('')),
  // expect_lint: only_kit_pieces
  TextButton.icon(onPressed: noop, label: const Text('')),
  // expect_lint: only_kit_pieces
  OutlinedButton(onPressed: noop, child: const Text('')),
  // expect_lint: only_kit_pieces
  OutlinedButton.icon(onPressed: noop, label: const Text('')),
  // expect_lint: only_kit_pieces
  IconButton(onPressed: noop, icon: const Icon(Icons.add)),
  // expect_lint: only_kit_pieces
  FloatingActionButton(onPressed: noop),
  // expect_lint: only_kit_pieces
  FloatingActionButton.extended(onPressed: noop, label: const Text('')),
  // expect_lint: only_kit_pieces
  const Card(),
  // expect_lint: only_kit_pieces
  const ListTile(),
  // expect_lint: only_kit_pieces
  const TextField(),
  // expect_lint: only_kit_pieces
  TextFormField(),
  // expect_lint: only_kit_pieces
  Checkbox(value: false, onChanged: changed),
  // expect_lint: only_kit_pieces
  Switch(value: false, onChanged: changed),
  // expect_lint: only_kit_pieces
  Radio<int>(value: 0),
  // expect_lint: only_kit_pieces
  const Chip(label: Text('')),
  // expect_lint: only_kit_pieces
  FilterChip(label: const Text(''), onSelected: changed),
  // expect_lint: only_kit_pieces
  ChoiceChip(label: const Text(''), selected: false),
  // expect_lint: only_kit_pieces
  ActionChip(label: const Text(''), onPressed: noop),
  // expect_lint: only_kit_pieces
  const InputChip(label: Text('')),
  // expect_lint: only_kit_pieces
  const SnackBar(content: Text('')),
  // expect_lint: only_kit_pieces
  const AlertDialog(),
  // expect_lint: only_kit_pieces
  const CircularProgressIndicator(),
  // expect_lint: only_kit_pieces
  const LinearProgressIndicator(),
  // expect_lint: only_kit_pieces
  const BoxShadow(),
  // expect_lint: only_kit_pieces
  const TextStyle(),
  // expect_lint: only_kit_pieces
  CheckboxListTile(value: false, onChanged: changed),
  // expect_lint: only_kit_pieces
  SwitchListTile(value: false, onChanged: changed),
  // expect_lint: only_kit_pieces
  DropdownButtonFormField<int>(items: const [], onChanged: changed),
  // expect_lint: only_kit_pieces
  SegmentedButton<int>(segments: const [], selected: const {}),
  // expect_lint: only_kit_pieces
  material.ElevatedButton(onPressed: noop, child: const Text('')),
  // expect_lint: only_kit_pieces
  Btn(onPressed: noop, child: const Text('')),
  // expect_lint: only_kit_pieces
  CircularProgressIndicator.new,
];

List<Object> kitPieces(BuildContext context) => [
  const AppCard(child: Text('')),
  Text('', style: Theme.of(context).textTheme.bodyMedium),
];

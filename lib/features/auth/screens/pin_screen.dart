import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';
import 'package:tagihanku/data/services/local_storage_service.dart';

enum PinMode { setup, verify }

class PinScreen extends ConsumerStatefulWidget {
  final PinMode mode;
  final VoidCallback? onSuccess;

  const PinScreen({super.key, required this.mode, this.onSuccess});

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen> {
  final List<String> _pin = [];
  String? _firstPin; // For setup confirmation
  final LocalStorageService _storage = LocalStorageService();

  void _onNumberPressed(String number) {
    if (_pin.length < 4) {
      setState(() {
        _pin.add(number);
      });

      if (_pin.length == 4) {
        _processPin();
      }
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin.removeLast();
      });
    }
  }

  Future<void> _processPin() async {
    final l10n = AppLocalizations.of(context);
    final enteredPin = _pin.join();

    if (widget.mode == PinMode.verify) {
      final savedPin = _storage.getPin();
      if (enteredPin == savedPin) {
        if (widget.onSuccess != null) {
          widget.onSuccess!();
        } else {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } else {
        _showError(l10n.translate('pin_mismatch'));
        setState(() {
          _pin.clear();
        });
      }
    } else {
      // Setup mode
      if (_firstPin == null) {
        setState(() {
          _firstPin = enteredPin;
          _pin.clear();
        });
      } else {
        if (enteredPin == _firstPin) {
          await _storage.savePin(enteredPin);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.translate('pin_setup_success'))),
            );
            if (widget.onSuccess != null) {
              widget.onSuccess!();
            } else {
              Navigator.pop(context);
            }
          }
        } else {
          _showError(l10n.translate('pin_mismatch'));
          setState(() {
            _firstPin = null;
            _pin.clear();
          });
        }
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String title = widget.mode == PinMode.verify 
        ? l10n.translate('enter_pin') 
        : (_firstPin == null ? l10n.translate('setup_pin') : l10n.translate('confirm_pin'));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Icon(Icons.lock_outline, size: 64, color: Colors.blue),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) => _buildPinDot(index < _pin.length)),
            ),
            const Spacer(),
            _buildKeypad(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPinDot(bool filled) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? Colors.blue : Colors.grey[300],
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['1', '2', '3'].map((n) => _buildKey(n)).toList(),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['4', '5', '6'].map((n) => _buildKey(n)).toList(),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['7', '8', '9'].map((n) => _buildKey(n)).toList(),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 80),
            _buildKey('0'),
            _buildBackspaceKey(),
          ],
        ),
      ],
    );
  }

  Widget _buildKey(String number) {
    return InkWell(
      onTap: () => _onNumberPressed(number),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 80,
        height: 80,
        alignment: Alignment.center,
        child: Text(
          number,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildBackspaceKey() {
    return InkWell(
      onTap: _onBackspace,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 80,
        height: 80,
        alignment: Alignment.center,
        child: const Icon(Icons.backspace_outlined, size: 28),
      ),
    );
  }
}

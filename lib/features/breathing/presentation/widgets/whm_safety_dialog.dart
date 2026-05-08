import 'package:flutter/material.dart';

/// SharedPreferences key for the one-time WHM safety acknowledgment.
const kWhmSafetyAcknowledgedKey = 'whm_safety_acknowledged';

/// Shows a one-time safety warning dialog before the first WHM session.
///
/// Returns `true` if the user acknowledged the warning, `false`/`null` if
/// dismissed.
Future<bool?> showWhmSafetyDialog(BuildContext context) => showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Safety Warning'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'The Wim Hof Method breathing technique involves controlled '
                'hyperventilation and extended breath holds. Please review '
                'the following before proceeding.',
              ),
              SizedBox(height: 16),
              Text(
                'Do NOT practice if you have:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                '\u2022 Epilepsy or seizure disorders\n'
                '\u2022 Coronary heart disease or arrhythmias\n'
                '\u2022 History of stroke or heart failure\n'
                '\u2022 Uncontrolled hypertension (or on BP medication)\n'
                '\u2022 Pregnancy\n'
                "\u2022 Raynaud's Syndrome (Type II)\n"
                '\u2022 Kidney failure\n'
                '\u2022 Recent surgery\n'
                '\u2022 History of fainting',
              ),
              SizedBox(height: 16),
              Text(
                'NEVER practice:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                '\u2022 In or near water\n'
                '\u2022 While driving or operating machinery\n'
                '\u2022 While standing (sit or lie down only)',
              ),
              SizedBox(height: 16),
              Text(
                'Temporary loss of consciousness is possible. Always practice '
                'in a safe environment.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('I Understand'),
          ),
        ],
      ),
    );

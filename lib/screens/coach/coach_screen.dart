import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/app_models.dart';
import '../../providers/app_state.dart';

class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF082534), Color(0xFF1D1C12)]),
          ),
          child: Row(children: [
            IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.auto_awesome, color: AppColors.cyan)),
            const Expanded(child: Text('Beslenme Koçu', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, fontFamily: 'serif'))),
            IconButton.filled(onPressed: () {}, icon: const Icon(Icons.help_outline), style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.ink)),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: state.messages.length + (state.coachLoading ? 1 : 0),
            itemBuilder: (_, index) {
              if (index == state.messages.length) {
                return const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: CircularProgressIndicator(color: AppColors.cyan),
                  ),
                );
              }
              return _Bubble(message: state.messages[index]);
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(left: 18, right: 18, bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 10 : 0),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.panel2, borderRadius: BorderRadius.circular(28), border: Border.all(color: AppColors.line, width: 2)),
                child: Column(children: [
                  TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(hintText: "Nova'ya beslenme hakkında sor...", border: InputBorder.none),
                  ),
                  const Divider(color: AppColors.line),
                  Row(children: [
                    IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.add)),
                    IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.mic)),
                    const Spacer(),
                    IconButton.filled(
                      onPressed: () {
                        context.read<AppState>().sendMessage(controller.text);
                        controller.clear();
                      },
                      icon: const Icon(Icons.arrow_upward),
                      style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.ink),
                    ),
                  ]),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Bu uygulama tıbbi tavsiye yerine geçmez. Sağlık sorunları için doktora danışın.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessage message;
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .82),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: message.isUser ? AppColors.cyan.withValues(alpha: .16) : AppColors.panel,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: message.isUser ? AppColors.cyan : AppColors.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!message.isUser)
            Text(message.offline ? 'NOVA KOÇ • ÇEVRİMDIŞI ÖNERİ' : 'NOVA KOÇ', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w900, letterSpacing: 2)),
          if (!message.isUser) const SizedBox(height: 8),
          Text(message.text, style: Theme.of(context).textTheme.bodyLarge),
        ]),
      ),
    );
  }
}

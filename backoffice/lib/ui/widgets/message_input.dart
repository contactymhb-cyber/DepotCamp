import "package:depotcamp_backoffice/state/client/client_cubit.dart";
import "package:depotcamp_backoffice/state/client/client_state.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

class MessageInput extends StatefulWidget {
  const MessageInput({required this.onSendMessage, super.key});

  final ValueChanged<String> onSendMessage;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ClientCubit, ClientState>(
    builder: (context, state) {
      return Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Attachment button
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: state.sendingChatMessage || state.selectedClient == null
                      ? null // Disable when sending or no client selected
                      : () async {
                          await context.read<ClientCubit>().pickAndShowAttachmentPreview(context);
                        },
                  tooltip: 'Joindre un fichier',
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: TextFormField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Écrire un message...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(
                          color: Colors.grey.withOpacity(0.4),
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: state.sendingChatMessage || state.selectedClient == null
                          ? null // Disable when sending or no client selected
                          : () {
                              if (_formKey.currentState!.validate()) {
                                if (_controller.text.isNotEmpty) {
                                  widget.onSendMessage(_controller.text);
                                  _controller.clear();
                                }
                              }
                            },
                      child: Container(
                        width: 45,
                        height: 45,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: state.sendingChatMessage || state.selectedClient == null
                              ? Colors.grey // Grey when disabled
                              : Colors.blueAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Builder(
                          builder: (context) {
                            if (state.sendingChatMessage) {
                              return const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                                constraints: BoxConstraints.tightFor(
                                  width: 16,
                                  height: 16,
                                ),
                              );
                            }
                            return const Icon(Icons.send, color: Colors.white);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

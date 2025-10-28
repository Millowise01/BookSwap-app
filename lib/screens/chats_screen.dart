import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/swap_provider.dart';
import '../models/swap_model.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: Consumer<SwapProvider>(
        builder: (context, swapProvider, child) {
          return StreamBuilder<List<SwapModel>>(
            stream: swapProvider.getUserSwaps(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No active chats'));
              }

              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final swap = snapshot.data![index];
                  return ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    title: Text('Swap Request'),
                    subtitle: Text('Status: ${swap.state}'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Chat feature coming soon!')),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
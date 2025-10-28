import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/book_provider.dart';
import '../providers/swap_provider.dart';
import '../providers/auth_provider.dart';
import '../models/book_model.dart';

class BrowseListingsScreen extends StatelessWidget {
  const BrowseListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Browse Books')),
      body: Consumer<BookProvider>(
        builder: (context, bookProvider, child) {
          return StreamBuilder<List<BookModel>>(
            stream: bookProvider.getAllBooks(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No books available'));
              }

              final currentUserId = context.read<AuthProvider>().currentUser?.uid;
              final books = snapshot.data!.where((book) => book.ownerId != currentUserId).toList();

              return ListView.builder(
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index];
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: CachedNetworkImage(
                        imageUrl: book.imageUrl,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const CircularProgressIndicator(),
                        errorWidget: (context, url, error) => const Icon(Icons.book),
                      ),
                      title: Text(book.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Author: ${book.author}'),
                          Text('Wants: ${book.swapFor}'),
                          Text('Condition: ${book.condition}'),
                          Text('Status: ${book.status}'),
                        ],
                      ),
                      trailing: book.status == 'Active' 
                          ? ElevatedButton(
                              onPressed: () => _initiateSwap(context, book),
                              child: const Text('Swap'),
                            )
                          : Text(book.status),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _initiateSwap(BuildContext context, BookModel book) async {
    String? error = await context.read<SwapProvider>().initiateSwap(
      book.id,
      book.ownerId,
    );

    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Swap request sent!')),
      );
    }
  }
}
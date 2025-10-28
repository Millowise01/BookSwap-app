import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/book_provider.dart';
import '../providers/swap_provider.dart';
import '../models/book_model.dart';
import 'post_book_screen.dart';
import 'edit_book_screen.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Books'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PostBookScreen()),
            ),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Consumer<BookProvider>(
        builder: (context, bookProvider, child) {
          return StreamBuilder<List<BookModel>>(
            stream: bookProvider.getUserBooks(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No books posted yet'));
              }

              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final book = snapshot.data![index];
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
                          Text('Status: ${book.status}'),
                        ],
                      ),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete'),
                          ),
                          if (book.status == 'Pending')
                            const PopupMenuItem(
                              value: 'respond',
                              child: Text('Respond to Swap'),
                            ),
                        ],
                        onSelected: (value) => _handleMenuAction(context, value, book),
                      ),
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

  void _handleMenuAction(BuildContext context, String action, BookModel book) {
    switch (action) {
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EditBookScreen(book: book)),
        );
        break;
      case 'delete':
        _deleteBook(context, book.id);
        break;
      case 'respond':
        _showSwapResponseDialog(context, book);
        break;
    }
  }

  Future<void> _deleteBook(BuildContext context, String bookId) async {
    String? error = await context.read<BookProvider>().deleteBook(bookId);
    
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  void _showSwapResponseDialog(BuildContext context, BookModel book) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Respond to Swap Request'),
        content: const Text('Do you want to accept or reject this swap?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _respondToSwap(context, book.swapOfferId!, 'Rejected');
            },
            child: const Text('Reject'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _respondToSwap(context, book.swapOfferId!, 'Accepted');
            },
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }

  Future<void> _respondToSwap(BuildContext context, String swapId, String response) async {
    String? error = await context.read<SwapProvider>().respondToSwap(swapId, response);
    
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Swap $response')),
      );
    }
  }
}
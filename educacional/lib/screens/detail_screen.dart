import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailScreen extends StatefulWidget {
  final String videoId;
  final String title;
  final String description;
  final String imageUrl;
  final String category;

  const DetailScreen({
    super.key,
    required this.videoId,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.category,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _supabase = Supabase.instance.client;
  bool _isFavorite = false;
  bool _isLoading = true;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _getUserAndCheckFavorite();
  }

  Future<void> _getUserAndCheckFavorite() async {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      _userId = user.id;
      await _checkIfFavorite();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _checkIfFavorite() async {
    try {
      final response = await _supabase
          .from('favorites')
          .select()
          .eq('user_id', _userId!)
          .eq('video_id', widget.videoId);

      setState(() => _isFavorite = response.isNotEmpty);
    } catch (e) {
      // Erro silencioso
    }
  }

  Future<void> _toggleFavorite() async {
    if (_userId == null) return;

    try {
      if (_isFavorite) {
        await _supabase
            .from('favorites')
            .delete()
            .eq('user_id', _userId!)
            .eq('video_id', widget.videoId);

        setState(() => _isFavorite = false);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Removido dos favoritos')),
          );
        }
      } else {
        await _supabase.from('favorites').insert({
          'user_id': _userId!,
          'video_id': widget.videoId,
          'title': widget.title,
          'image_url': widget.imageUrl,
          'category': widget.category,
          'created_at': DateTime.now().toIso8601String(),
        });

        setState(() => _isFavorite = true);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Adicionado aos favoritos!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _addToHistory() async {
    if (_userId == null) return;

    try {
      await _supabase.from('history').insert({
        'user_id': _userId!,
        'video_id': widget.videoId,
        'title': widget.title,
        'image_url': widget.imageUrl,
        'watched_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Adicionado ao histórico!')),
        );
      }
    } catch (e) {
      // Erro silencioso
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            backgroundColor: Colors.green.shade50,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.green),
              onPressed: () => context.go('/home'), // Volta para Home
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    widget.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image,
                            size: 80, color: Colors.green),
                      );
                    },
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.green.shade50.withOpacity(0.7),
                          Colors.green.shade50,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              title: Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.red : Colors.green,
                ),
                onPressed: _toggleFavorite,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.category,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Sinopse',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _addToHistory();
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Reproduzindo...'),
                            content:
                                const Text('Simulação de reprodução do vídeo'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Fechar'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow, size: 28),
                      label: const Text(
                        'Assistir Agora',
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

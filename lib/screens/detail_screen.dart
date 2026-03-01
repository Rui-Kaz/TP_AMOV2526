import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/point_interess.dart';
import '../providers/data_provider.dart';
import '../services/image_service.dart';

class DetailScreen extends StatefulWidget {
  final PontoInteresse point;

  const DetailScreen({super.key, required this.point});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  void _checkFavoriteStatus() async {
    final dataProvider = context.read<DataProvider>();
    if (widget.point.id != null) {
      bool favStatus = await dataProvider.isFavorite(widget.point.id!);
      setState(() => _isFav = favStatus);
    }
  }

  void _onFavoritePressed() async {
    if (widget.point.id == null) return;
    final dataProvider = context.read<DataProvider>();
    bool newStatus = await dataProvider.toggleFavorite(widget.point.id!);

    setState(() => _isFav = newStatus);

    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus ? l10n.addedToFavorites : l10n.removedFromFavorites,
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(widget.point.name)),
      floatingActionButton: FloatingActionButton(
        onPressed: _onFavoritePressed,
        backgroundColor: Colors.white,
        child: Icon(
          _isFav ? Icons.favorite : Icons.favorite_border,
          color: Colors.red,
          size: 30,
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 800),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              ),
              child: child,
            ),
          );
        },
        child: OrientationBuilder(
          key: ValueKey(MediaQuery.of(context).orientation),
          builder: (context, orientation) {
            final Widget imagem = ImageService.buildImage(
              widget.point.image,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
            );

            final Widget conteudo = Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título e Preço
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.point.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.point.averagePrice,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Informações (Horário e Localização)
                  _buildInfoRow(
                    Icons.access_time,
                    '${l10n.schedule}:',
                    widget.point.schedule,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    Icons.location_on,
                    '${l10n.location}:',
                    widget.point.location,
                  ),
                  if (widget.point.districtName != null) ...[
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      Icons.map,
                      '${l10n.district}:',
                      widget.point.districtName!,
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),

                  // Descrição Completa
                  Text(
                    l10n.description,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.point.description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),

                  // Espaço extra no fundo para o botão FAB não tapar o texto
                  const SizedBox(height: 80),
                ],
              ),
            );

            // montar o layout
            if (orientation == Orientation.portrait) {
              // modo portrait: Coluna Simples
              return SingleChildScrollView(
                child: Column(children: [imagem, conteudo]),
              );
            } else {
              // modo landscape: Split View (Lado a Lado)
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Expanded obriga a imagem a ocupar 50% da largura (flex: 1)
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: double.infinity, // Ocupa a altura toda disponível
                      child: imagem,
                    ),
                  ),
                  // Expanded obriga o texto a ocupar os outros 50%
                  Expanded(
                    flex: 1,
                    child: SingleChildScrollView(
                      // Scroll independente para o texto
                      child: conteudo,
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  // Widget auxiliar para as linhas de informação
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text('$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
        Expanded(child: Text(value)),
      ],
    );
  }
}

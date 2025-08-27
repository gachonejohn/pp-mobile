import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/post.dart';
import '../bloc/post_bloc.dart';
import '../bloc/post_event.dart';
import '../bloc/post_state.dart';

class PostImageManagerPage extends StatefulWidget {
  final String postId;
  final List<PostImage> currentImages;

  const PostImageManagerPage({
    super.key,
    required this.postId,
    required this.currentImages,
  });

  @override
  State<PostImageManagerPage> createState() => _PostImageManagerPageState();
}

class _PostImageManagerPageState extends State<PostImageManagerPage> {
  List<PostImage> images = [];
  bool isLoading = false;
  bool showSetPrimarySuccess = false;

  @override
  void initState() {
    super.initState();
    _fetchImages();
  }

  void _fetchImages() {
    setState(() => isLoading = true);
    context.read<PostBloc>().add(FetchPostDetail(widget.postId));
  }

  Future<bool> _confirmDeleteImage() async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Image'),
            content: const Text('Are you sure you want to delete this image? This cannot be undone.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
            ],
          ),
        ) ??
        false;
  }

  void _deleteImage(int imageId) async {
    final confirmed = await _confirmDeleteImage();
    if (!confirmed) return;
    context.read<PostBloc>().add(DeletePostImageEvent(widget.postId, imageId));
  }

  void _setPrimary(int imageId) {
    setState(() => isLoading = true);
    context.read<PostBloc>().add(SetPrimaryPostImageEvent(widget.postId, imageId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PostBloc, PostState>(
      listener: (context, state) async {
        if (state is PostDetailLoaded) {
          setState(() {
            images = List.from(state.post.images);
            isLoading = false;
          });
        }
        if (state is PostOperationSuccess) {
          if (state.message == 'Image deleted successfully') {
            _fetchImages();
          }
          if (state.message == 'Primary image updated') {
            setState(() {
              showSetPrimarySuccess = true;
              isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Primary image set successfully')),
            );
            await Future.delayed(const Duration(milliseconds: 500));
            setState(() => showSetPrimarySuccess = false);
            _fetchImages();
          }
        }
        if (state is PostLoading) {
          setState(() => isLoading = true);
        }
        if (state is PostOperationFailure) {
          setState(() => isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manage Images'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: "Reload Images",
              onPressed: _fetchImages,
            ),
          ],
        ),
        body: Stack(
          children: [
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : (images.isEmpty
                    ? const Center(child: Text("No images found."))
                    : ListView.builder(
                        itemCount: images.length,
                        itemBuilder: (context, i) {
                          final img = images[i];
                          return ListTile(
                            leading: Image.network(img.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
                            title: Text('Image #$i (id: ${img.id})'),
                            subtitle: img.isPrimary
                                ? const Text('Primary', style: TextStyle(color: Colors.green))
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!img.isPrimary)
                                  Tooltip(
                                    message: 'Set as primary',
                                    child: SizedBox(
                                      height: 36,
                                      child: ElevatedButton(
                                        onPressed: () => _setPrimary(img.id),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFFFF8C00),
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(90, 36),
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: const Text(
                                          'Set Primary',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            fontFamily: 'Inter',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteImage(img.id),
                                ),
                              ],
                            ),
                          );
                        },
                      )),
          ],
        ),
      ),
    );
  }
}
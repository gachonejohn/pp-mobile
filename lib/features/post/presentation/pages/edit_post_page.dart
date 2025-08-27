import 'package:go_router/go_router.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:petropal/features/profile/domain/entities/account.dart';
import 'package:petropal/features/profile/domain/entities/user_profile.dart';
import '../../domain/entities/post.dart';
import '../bloc/post_bloc.dart';
import '../bloc/post_event.dart';
import '../bloc/post_state.dart';
import 'package:petropal/features/profile/presentation/bloc/profile_bloc.dart';
// Import the custom bottom nav widget
import 'package:petropal/features/home/presentation/widgets/custom_bottom_nav.dart';

class CategoryDropDownModel {
  final String id;
  final String name;
  CategoryDropDownModel({required this.id, required this.name});
}

class EditPostPage extends StatefulWidget {
  final Post? post;
  const EditPostPage({super.key, this.post});

  @override
  State<EditPostPage> createState() => _EditPostPageState();
}

class _EditPostPageState extends State<EditPostPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descriptionController;
  String title = '';
  String description = '';
  String location = '';
  String price = '';
  String currency = "KES";
  CategoryDropDownModel? selectedCategory;
  List<CategoryDropDownModel> categories = [];
  List<PostImage> existingImages = [];
  List<File> pickedImages = [];
  List<Uint8List> webImages = [];
  List<String> webImageNames = [];
  String categoryError = '';
  bool loadingCategories = false;
  List<int> imagesToRemove = [];

  final List<String> currencyList = ["KES", "TZS", "CDF", "USD", "XAF", "SDG"];

  Account? account;
  UserProfile? userProfile;

  bool deletingPost = false;

  @override
  void initState() {
    super.initState();
    if (widget.post != null) {
      title = widget.post!.title;
      description = widget.post!.description;
      location = widget.post!.location;
      // SPLIT PRICE AND CURRENCY
      price = widget.post!.price ?? '';
      if (price.isNotEmpty) {
        final parts = price.split(' ');
        if (parts.length > 1) {
          currency = parts[0];
          price = parts.sublist(1).join(' ');
        } else {
          currency = "KES";
        }
      }
      selectedCategory = widget.post!.category.id.isNotEmpty
          ? CategoryDropDownModel(
              id: widget.post!.category.id,
              name: widget.post!.category.name,
            )
          : null;
      existingImages = List.from(widget.post!.images);
    }
    _descriptionController = TextEditingController(text: description);
    context.read<PostBloc>().add(const FetchCategoriesEvent());
    // Always fetch latest post detail to get all images
    if (widget.post != null) {
      context.read<PostBloc>().add(FetchPostDetail(widget.post!.postId));
    }
    // Fetch profile if not already loaded
    // This is important for displaying the profile image and name/company name
    if (context.read<ProfileBloc>().state is! ProfileLoaded) {
      context.read<ProfileBloc>().add(const GetProfileEvent());
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      if (selectedCategory == null) {
        setState(() => categoryError = 'Select category');
        return;
      }
      List imagesToUpload = [];
      if (kIsWeb && webImages.isNotEmpty) {
        imagesToUpload.addAll(webImages);
      } else if (pickedImages.isNotEmpty) {
        imagesToUpload.addAll(pickedImages);
      }

      if (widget.post != null) {
        context.read<PostBloc>().add(UpdatePostEvent(
              postId: widget.post!.postId,
              title: title,
              description: _descriptionController.text,
              categorySlug: selectedCategory!.id,
              location: location,
              images: imagesToUpload,
              removeImages: imagesToRemove,
              price: price.isNotEmpty ? "$currency $price" : "",
            ));
      } else {
        context.read<PostBloc>().add(CreatePostEvent(
              title: title,
              description: _descriptionController.text,
              categorySlug: selectedCategory!.id,
              location: location,
              price: price.isNotEmpty ? "$currency $price" : "",
              images: imagesToUpload,
            ));
      }
    }
  }

  Future<void> pickImages() async {
    if (kIsWeb) {
      final pickedFiles = await ImagePicker().pickMultiImage();
      if (pickedFiles != null) {
        for (final xFile in pickedFiles) {
          final bytes = await xFile.readAsBytes();
          setState(() {
            if (webImages.length < 5) {
              webImages.add(bytes);
              webImageNames.add(xFile.name);
            }
          });
        }
      }
    } else {
      final picker = ImagePicker();
      final pickedFiles = await picker.pickMultiImage();
      if (pickedFiles != null) {
        setState(() {
          for (var file in pickedFiles) {
            if (pickedImages.length < 5) pickedImages.add(File(file.path));
          }
        });
      }
    }
  }

  // Show confirmation dialog before deleting an image
  Future<bool> _confirmDeleteImage() async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Image'),
            content: const Text(
                'Are you sure you want to delete this image? This action cannot be undone.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Delete',
                      style: TextStyle(color: Colors.red))),
            ],
          ),
        ) ??
        false;
  }

  // Show confirmation dialog before deleting the post
  Future<bool> _confirmDeletePost() async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Post'),
            content: const Text(
                'Are you sure you want to delete this post? This action cannot be undone.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Delete',
                      style: TextStyle(color: Colors.red))),
            ],
          ),
        ) ??
        false;
  }

  // Immediately delete image from backend
  Future<void> _deleteExistingImage(PostImage img) async {
    final confirmed = await _confirmDeleteImage();
    if (!confirmed) return;
    if (widget.post == null) return;

    context
        .read<PostBloc>()
        .add(DeletePostImageEvent(widget.post!.postId, img.id));
  }

  // Delete post (with confirmation)
  Future<void> _deletePost() async {
    final confirmed = await _confirmDeletePost();
    if (!confirmed || widget.post == null) return;
    setState(() => deletingPost = true);
    context.read<PostBloc>().add(DeletePostEvent(widget.post!.postId));
  }

  // ===== MODAL NAVIGATION PAGES =====

  Future<void> _showSetTitlePage() async {
    final result = await context.push<String>('/edit-post/set-title', extra: {
      'label': "Set Title",
      'hintText': "Enter title",
      'value': title,
      'applyColor': const Color(0xFFFF8C00),
    });
    if (result != null && result is String) {
      setState(() {
        title = result;
      });
    }
  }

  Future<void> _showSetLocationPage() async {
    final result =
        await context.push<String>('/edit-post/set-location', extra: {
      'label': "Set Location",
      'hintText': "Enter location",
      'value': location,
      'applyColor': const Color(0xFFFF8C00),
    });
    if (result != null && result is String) {
      setState(() {
        location = result;
      });
    }
  }

  Future<void> _showSetPricePage() async {
    final result =
        await context.push<Map<String, String>>('/edit-post/set-price', extra: {
      'price': price,
      'currency': currency,
      'currencyList': currencyList,
    });
    if (result != null && result is Map) {
      setState(() {
        price = result['price'] ?? "";
        currency = result['currency'] ?? "KES";
      });
    }
  }

  Future<void> _showSetCategoryPage() async {
    final result = await context
        .push<CategoryDropDownModel>('/edit-post/set-category', extra: {
      'categories': categories,
      'selected': selectedCategory,
    });
    if (result != null && result is CategoryDropDownModel) {
      setState(() {
        selectedCategory = result;
      });
    }
  }

  Future<void> _showMediaBottomSheet() async {
    await showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: _buildPhotoSection(),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    );
    setState(() {});
  }

  Widget _buildPhotoSection() {
    final totalImages = existingImages.length +
        (kIsWeb ? webImages.length : pickedImages.length);
    return SizedBox(
      height: 200,
      child: Row(
        children: [
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ...existingImages.map((img) {
                  return Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.all(4),
                        width: 150,
                        height: 150,
                        child: Image.network(img.imageUrl,
                            width: 150, height: 150, fit: BoxFit.cover),
                      ),
                      // Delete icon (now calls backend!)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => _deleteExistingImage(img),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.delete,
                                color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: img.isPrimary ? Colors.orange : Colors.grey,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            img.isPrimary ? 'Primary' : 'Secondary',
                            style: const TextStyle(
                                fontSize: 10, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
                ...(kIsWeb
                    ? List.generate(webImages.length, (index) {
                        return Stack(
                          children: [
                            Container(
                              margin: const EdgeInsets.all(4),
                              width: 150,
                              height: 150,
                              child: Image.memory(webImages[index],
                                  width: 150, height: 150, fit: BoxFit.cover),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    webImages.removeAt(index);
                                    webImageNames.removeAt(index);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        );
                      })
                    : List.generate(pickedImages.length, (index) {
                        return Stack(
                          children: [
                            Container(
                              margin: const EdgeInsets.all(4),
                              width: 150,
                              height: 150,
                              child: Image.file(pickedImages[index],
                                  width: 150, height: 150, fit: BoxFit.cover),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    pickedImages.removeAt(index);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        );
                      })),
                if (totalImages < 5)
                  GestureDetector(
                    onTap: pickImages,
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF6C7278)),
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFFFFFFF),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo,
                              size: 32, color: Color(0xFF6C7278)),
                          SizedBox(height: 8),
                          Text('Add Photo',
                              style: TextStyle(
                                  fontSize: 14, color: Color(0xFF6C7278))),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainIconsRow() {
    return SizedBox(
      height: 86,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _MainIconButton(
            icon: Icons.title,
            label: "Title",
            onTap: _showSetTitlePage,
            active: title.isNotEmpty,
          ),
          _MainIconButton(
            icon: Icons.image_outlined,
            label: "Media",
            onTap: _showMediaBottomSheet,
            active: (pickedImages.isNotEmpty ||
                webImages.isNotEmpty ||
                existingImages.isNotEmpty),
          ),
          _MainIconButton(
            icon: Icons.location_on_outlined,
            label: "Location",
            onTap: _showSetLocationPage,
            active: location.isNotEmpty,
          ),
          _MainIconButton(
            icon: Icons.grid_view_rounded,
            label: "Category",
            onTap: _showSetCategoryPage,
            active: selectedCategory != null,
          ),
          _MainIconButton(
            icon: Icons.sell_outlined,
            label: "Price",
            onTap: _showSetPricePage,
            active: price.isNotEmpty,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Account? account) {
    String? profileImage;
    String displayName = "Anyone";
    if (account != null) {
      // Use company name first, then full name, fallback to "Anyone"
      final companyName = account.profile?.companyName;
      final fullName = account.fullName;
      if (companyName != null && companyName.isNotEmpty) {
        displayName = companyName;
      } else if (fullName != null && fullName.isNotEmpty) {
        displayName = fullName;
      }
      profileImage = account.profile?.profilePicture;
    }

    Widget avatarWidget;
    if (profileImage != null && profileImage.isNotEmpty) {
      avatarWidget = ClipOval(
        child: Image.network(
          profileImage,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildDefaultProfileIcon();
          },
        ),
      );
    } else {
      avatarWidget = _buildDefaultProfileIcon();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 16),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: avatarWidget,
          ),
          const SizedBox(width: 8),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: displayName,
              icon: const Icon(Icons.keyboard_arrow_down, size: 18),
              items: [
                DropdownMenuItem(value: displayName, child: Text(displayName)),
              ],
              onChanged: (_) {},
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.access_time),
            onPressed: () {},
            color: Colors.grey,
          ),
          const SizedBox(width: 4),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8C00),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: _submit,
            child: const Text(
              'Post',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (widget.post != null) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: "Delete Post",
              onPressed: deletingPost ? null : _deletePost,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDefaultProfileIcon() {
    return Container(
      width: 50,
      height: 50,
      decoration: const BoxDecoration(
        color: Color(0xFF6366F1),
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Icon(
          Icons.person,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }

  Widget _buildDescriptionInput() {
    return TextFormField(
      key: const Key("desc_field"),
      controller: _descriptionController,
      decoration: const InputDecoration(
        border: InputBorder.none,
        hintText: "Describe your energy product or service in detail...",
        hintStyle: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w400,
          fontSize: 14,
          color: Color(0xFF636363),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      ),
      style: const TextStyle(
          fontFamily: 'Inter', fontWeight: FontWeight.w400, fontSize: 14),
      maxLines: 6,
      minLines: 4,
      onChanged: (v) {
        if (v.length > 350) {
          _descriptionController.text = v.substring(0, 350);
          _descriptionController.selection = TextSelection.fromPosition(
            TextPosition(offset: 350),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Description should not exceed 350 characters',
                  style: TextStyle(color: Colors.white)),
              backgroundColor: Colors.red,
            ),
          );
        }
        description = _descriptionController.text;
      },
      validator: (v) {
        if (v == null || v.isEmpty) {
          return 'Enter description';
        }
        if (v.length > 350) {
          return 'Description should not exceed 350 characters';
        }
        return null;
      },
    );
  }

  void _reloadPostImages(Post post) {
    setState(() {
      existingImages = List.from(post.images);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PostBloc, PostState>(
          listener: (context, state) {
            if (state is PostDetailLoaded) {
              // Always update images on detail reload
              _reloadPostImages(state.post);
              // Also update other fields if needed...
            }
            if (state is PostOperationSuccess) {
              if (state.message == 'Image deleted successfully' &&
                  widget.post != null) {
                // Fetch post detail again to update images
                context.read<PostBloc>().add(FetchPostDetail(widget.post!.postId));
              }
              if (state.message == 'Post deleted successfully') {
                // Pop page after deletion
                context.pop(true);
              }
            }
            if (state is PostOperationFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(state.error,
                        style: const TextStyle(color: Colors.white)),
                    backgroundColor: Colors.red),
              );
            }
            if (state is CategoriesLoaded) {
              setState(() {
                categories = state.categories
                    .map<CategoryDropDownModel>(
                        (cat) => CategoryDropDownModel(id: cat.id, name: cat.name))
                    .toList();
                if (widget.post != null && widget.post!.category.id.isNotEmpty) {
                  final postCategoryId = widget.post!.category.id;
                  if (categories.any((c) => c.id == postCategoryId)) {
                    selectedCategory =
                        categories.firstWhere((c) => c.id == postCategoryId);
                  }
                } else if (state.selectedCategory != null &&
                    categories.any((c) => c.id == state.selectedCategory)) {
                  selectedCategory =
                      categories.firstWhere((c) => c.id == state.selectedCategory);
                } else {
                  selectedCategory = null;
                }
              });
            }
          },
        ),
      ],
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, profileState) {
          Account? accountForHeader;
          if (profileState is ProfileLoaded) {
            accountForHeader = profileState.account;
          }
          return BlocBuilder<PostBloc, PostState>(
            builder: (context, postState) {
              final isLoading = postState is PostLoading;
              return Scaffold(
                backgroundColor: const Color(0xFFFFFFFF),
                appBar: AppBar(
                  backgroundColor: const Color(0xFFFFFFFF),
                  elevation: 0,
                  title:
                      const Text("Edit Post", style: TextStyle(color: Colors.black)),
                  automaticallyImplyLeading: true,
                  iconTheme: const IconThemeData(color: Colors.black),
                ),
                body: Stack(
                  children: [
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Main content above nav bar
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildHeader(accountForHeader),
                                  _buildDescriptionInput(),
                                  if (title.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.title,
                                              size: 18, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Text(title,
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                  if (pickedImages.isNotEmpty ||
                                      webImages.isNotEmpty ||
                                      existingImages.isNotEmpty)
                                    SizedBox(
                                      height: 160,
                                      child: _buildPhotoSection(),
                                    ),
                                  if (location.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.location_on_outlined,
                                              size: 18, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Text(location,
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                  if (selectedCategory != null)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.grid_view_rounded,
                                              size: 18, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Text(selectedCategory!.name,
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                  if (price.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.sell_outlined,
                                              size: 18, color: Colors.grey),
                                          const SizedBox(width: 6),
                                          Text("$currency $price",
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                  const SizedBox(height: 30),
                                ],
                              ),
                            ),
                          ),
                          // Move nav row and custom bottom nav to the bottom
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 4, right: 4, bottom: 0, top: 0),
                                child: _buildMainIconsRow(),
                              ),
                              // Custom bottom nav
                              CustomBottomNav(
                                currentIndex: 3, // Feed is 3, adjust as needed
                                onTap: (index) {
                                  // Navigation handled in CustomBottomNav
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isLoading || deletingPost)
                      Container(
                        color: Colors.black12,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _MainIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  const _MainIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(42),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor:
                  active ? const Color(0xFFFFE3C0) : const Color(0xFFF5F6F7),
              child: Icon(icon, color: const Color(0xFF6C7278), size: 28),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(fontSize: 13, color: Color(0xFF6C7278))),
          ],
        ),
      ),
    );
  }
}

// ... rest of your SimpleFieldPage, SetPricePage, SetCategoryPage classes remain unchanged
// (You can keep their code as provided previously)
// ... rest of your SimpleFieldPage, SetPricePage, SetCategoryPage classes remain unchanged
// (You can keep their code as provided previously)

/// Generic simple field page for title/location
class SimpleFieldPage extends StatefulWidget {
  final String label;
  final String hintText;
  final String value;
  final Color applyColor;
  const SimpleFieldPage({
    super.key,
    required this.label,
    required this.hintText,
    required this.value,
    required this.applyColor,
  });

  @override
  State<SimpleFieldPage> createState() => _SimpleFieldPageState();
}

class _SimpleFieldPageState extends State<SimpleFieldPage> {
  late TextEditingController controller;
  @override
  void initState() {
    controller = TextEditingController(text: widget.value);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FB),
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 88,
        leading: TextButton(
          onPressed: () => context.pop(),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.only(left: 14, right: 8),
          ),
          child: const Text(
            "Cancel",
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              fontSize: 18,
              color: Color(0xFF636363),
            ),
          ),
        ),
        title: Text(
          widget.label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 20,
            color: Color(0xFF323232),
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: controller,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: Color(0xFF636363),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFEDF1F3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFEDF1F3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFFEDF1F3), width: 2),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.applyColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  context.pop(controller.text.trim());
                },
                child: const Text(
                  "Apply",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      fontFamily: 'Inter'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dynamic price page (currency + price)
class SetPricePage extends StatefulWidget {
  final String price;
  final String currency;
  final List<String> currencyList;
  const SetPricePage(
      {super.key,
      required this.price,
      required this.currency,
      required this.currencyList});
  @override
  State<SetPricePage> createState() => _SetPricePageState();
}

class _SetPricePageState extends State<SetPricePage> {
  late TextEditingController priceController;
  String currency = "KES";

  @override
  void initState() {
    priceController = TextEditingController(text: widget.price);
    currency = widget.currency;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FB),
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 88,
        leading: TextButton(
          onPressed: () => context.pop(),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.only(left: 14, right: 8),
          ),
          child: const Text(
            "Cancel",
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              fontSize: 18,
              color: Color(0xFF636363),
            ),
          ),
        ),
        title: const Text(
          "Set Price",
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 20,
            color: Color(0xFF323232),
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFEDF1F3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFEDF1F3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFFEDF1F3), width: 2),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              ),
              value: widget.currencyList.contains(currency)
                  ? currency
                  : widget.currencyList.first,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF111216),
              ),
              icon: const Icon(Icons.keyboard_arrow_down,
                  color: Color(0xFF636363)),
              items: widget.currencyList
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(
                          c,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: c == currency
                                ? FontWeight.w600
                                : FontWeight.w400,
                            fontSize: 14,
                            color: c == currency
                                ? const Color(0xFF111216)
                                : const Color(0xFF636363),
                          ),
                        ),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => currency = val);
              },
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: priceController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: "Enter your price",
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: Color(0xFF636363),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: Color(0xFFEDF1F3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: Color(0xFFEDF1F3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: Color(0xFFEDF1F3), width: 2),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: Color(0xFF111216),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8C00),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  context.pop({
                    'price': priceController.text.trim(),
                    'currency': currency,
                  });
                },
                child: const Text(
                  "Apply",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      fontFamily: 'Inter'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dynamic category selector page
class SetCategoryPage extends StatelessWidget {
  final List<CategoryDropDownModel> categories;
  final CategoryDropDownModel? selected;
  const SetCategoryPage({super.key, required this.categories, this.selected});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FB),
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 88,
        leading: TextButton(
          onPressed: () => context.pop(),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.only(left: 14, right: 8),
          ),
          child: const Text(
            "Cancel",
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              fontSize: 18,
              color: Color(0xFF636363),
            ),
          ),
        ),
        title: const Text(
          "Choose Category",
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 20,
            color: Color(0xFF323232),
          ),
        ),
        centerTitle: false,
      ),
      body: ListView.builder(
        itemCount: categories.length,
        padding: const EdgeInsets.symmetric(vertical: 18),
        itemBuilder: (context, idx) {
          final c = categories[idx];
          return ListTile(
            title: Text(
              c.name,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight:
                    selected?.id == c.id ? FontWeight.w600 : FontWeight.w400,
                fontSize: 14,
                color: selected?.id == c.id
                    ? const Color(0xFF111216)
                    : const Color(0xFF636363),
              ),
            ),
            trailing: selected?.id == c.id
                ? const Icon(Icons.check, color: Color(0xFFFF8C00))
                : null,
            onTap: () {
              context.pop(c);
            },
          );
        },
      ),
    );
  }
}

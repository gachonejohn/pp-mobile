import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();

  String selectedFuelType = 'Fuel Type';
  String selectedAvailability = 'Availability';
  String selectedLocation = 'Location';
  String selectedPriceRange = 'Price R';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Color(0xFF636363),
            size: 20,
          ),
          onPressed: () => context.pop(),
        ),
        title: Container(
          margin: const EdgeInsets.only(right: 12),
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF012F6B),
              width: 0.4,
            ),
          ),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(
              color: Color(0xFF636363),
              fontSize: 12,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
            ),
            decoration: const InputDecoration(
              hintText: 'Search for products, suppliers',
              hintStyle: TextStyle(
                color: Color(0xFF636363),
                fontSize: 12,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Icon(
                Icons.search,
                color: Color(0xFF636363),
                size: 18,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
          ),
        ),
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  _buildFilterChip(
                    selectedFuelType,
                    'Fuel Type',
                    ['Fuel Type', 'Petrol', 'Diesel', 'Electric', 'Hybrid'],
                    (value) => setState(() => selectedFuelType = value),
                  ),
                  const SizedBox(width: 10),
                  _buildFilterChip(
                    selectedAvailability,
                    'Availability',
                    ['Availability', 'In Stock', 'Out of Stock', 'Limited'],
                    (value) => setState(() => selectedAvailability = value),
                  ),
                  const SizedBox(width: 10),
                  _buildFilterChip(
                    selectedLocation,
                    'Location',
                    ['Location', 'Nairobi', 'Mombasa', 'Kisumu', 'Nakuru'],
                    (value) => setState(() => selectedLocation = value),
                  ),
                  const SizedBox(width: 10),
                  _buildFilterChip(
                    selectedPriceRange,
                    'Price R',
                    ['Price R', '0-1000', '1000-5000', '5000+'],
                    (value) => setState(() => selectedPriceRange = value),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ),
          ),
          // Empty State Content
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.search,
                    size: 80,
                    color: Color(0xFFE0E0E0),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Start searching for products',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Use the search bar above to find what you need',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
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

  Widget _buildFilterChip(
    String selectedValue,
    String defaultText,
    List<String> items,
    Function(String) onChanged,
  ) {
    return Container(
      height: 32,
      width: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFF6F6F6),
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedValue,
          isExpanded: true,
          icon: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: SvgPicture.string(
              '''<svg xmlns="http://www.w3.org/2000/svg" width="12" height="12" viewBox="0 0 23 22" fill="none">
                <path d="M6 8.25L11.5 13.75L17 8.25" stroke="#636363" stroke-width="1.83333" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>''',
              width: 10,
              height: 10,
            ),
          ),
          style: const TextStyle(
            color: Color(0xFF636363),
            fontSize: 12,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w400,
          ),
          onChanged: (String? newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
          items: items.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(
                  value,
                  style: TextStyle(
                    color: value == defaultText
                        ? const Color(0xFF636363)
                        : Colors.black87,
                    fontSize: 12,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }).toList(),
          dropdownColor: Colors.white,
          menuMaxHeight: 200,
        ),
      ),
    );
  }
}

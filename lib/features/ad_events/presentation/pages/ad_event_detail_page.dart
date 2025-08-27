import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/features/ad_events/presentation/bloc/ad_event_bloc.dart';
import 'package:petropal/features/ad_events/presentation/bloc/ad_event_event.dart';
import 'package:petropal/features/ad_events/presentation/bloc/ad_event_state.dart';
import 'package:petropal/features/home/presentation/widgets/custom_bottom_nav.dart';

class AdEventDetailPage extends StatelessWidget {
  final String adEventId;
  const AdEventDetailPage({super.key, required this.adEventId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: BlocProvider.of<AdEventBloc>(context)
        ..add(FetchAdEventDetail(adEventId)),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(), // <-- UPDATED
            color: Colors.black,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: BlocBuilder<AdEventBloc, AdEventState>(
          builder: (context, state) {
            if (state is AdEventLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is AdEventDetailLoaded) {
              final event = state.event;
              return ListView(
                padding:
                    const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 380,
                        constraints: const BoxConstraints(
                          minWidth: 0,
                          maxWidth: 500,
                          minHeight: 120,
                          maxHeight: 200,
                        ),
                        height: 180,
                        decoration: BoxDecoration(
                          image: event.bannerImage != null
                              ? DecorationImage(
                                  image: NetworkImage(event.bannerImage!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                          color: event.bannerImage == null
                              ? Colors.grey[300]
                              : null,
                        ),
                        child: event.bannerImage == null
                            ? const Center(
                                child: Icon(
                                  Icons.image,
                                  color: Colors.grey,
                                  size: 60,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.only(left: 6, right: 6),
                    child: Text(
                      event.title,
                      style: const TextStyle(
                        color: Color(0xFFFF8C00),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        shadows: [
                          Shadow(
                            color: Colors.black38,
                            offset: Offset(0, 2),
                            blurRadius: 4,
                          )
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Description Heading
                  const Padding(
                    padding: EdgeInsets.only(left: 6, right: 6, bottom: 2),
                    child: Text(
                      "Description",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  // Description
                  Padding(
                    padding: const EdgeInsets.only(left: 6, right: 6),
                    child: Text(
                      event.description ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Location Heading
                  const Padding(
                    padding: EdgeInsets.only(left: 6, right: 6, bottom: 2),
                    child: Text(
                      "Location",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 6, right: 6),
                    child: Text(
                      event.location ?? '',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Date Heading
                  const Padding(
                    padding: EdgeInsets.only(left: 6, right: 6, bottom: 2),
                    child: Text(
                      "Date",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 6, right: 6),
                    child: Text(
                      event.startDate != null
                          ? _formatDateRange(event.startDate, event.endDate)
                          : '',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              );
            } else if (state is AdEventError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox.shrink();
          },
        ),
        bottomNavigationBar: CustomBottomNav(
          currentIndex: 5, // Set the appropriate index for this page
          onTap: (index) {
            // Implement navigation logic as needed
            // Example:
            // if (index == 0) GoRouter.of(context).go('/');
          },
        ),
      ),
    );
  }
}

String _formatDateRange(String? start, String? end) {
  if (start == null) return '';
  final startDate = DateTime.tryParse(start);
  final endDate = end != null ? DateTime.tryParse(end) : null;

  if (startDate == null) return '';
  if (endDate != null && endDate.isAfter(startDate)) {
    final sameMonth = startDate.month == endDate.month;
    final month = _monthName(startDate.month);
    if (sameMonth) {
      return '${startDate.day.toString().padLeft(2, '0')} - ${endDate.day.toString().padLeft(2, '0')} $month';
    } else {
      return '${startDate.day.toString().padLeft(2, '0')} ${_monthName(startDate.month)} - ${endDate.day.toString().padLeft(2, '0')} ${_monthName(endDate.month)}';
    }
  } else {
    return '${startDate.day.toString().padLeft(2, '0')} ${_monthName(startDate.month)}';
  }
}

String _monthName(int month) {
  const months = [
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return months[month];
}
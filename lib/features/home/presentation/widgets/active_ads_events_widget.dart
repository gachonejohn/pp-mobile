import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../ad_events/presentation/bloc/ad_event_bloc.dart';
import '../../../ad_events/presentation/bloc/ad_event_event.dart';
import '../../../ad_events/presentation/bloc/ad_event_state.dart';

class ActiveAdsEventsWidget extends StatefulWidget {
  const ActiveAdsEventsWidget({super.key});

  @override
  State<ActiveAdsEventsWidget> createState() => _ActiveAdsEventsWidgetState();
}

class _ActiveAdsEventsWidgetState extends State<ActiveAdsEventsWidget> {
  @override
  void initState() {
    super.initState();
    context.read<AdEventBloc>().add(FetchHomeAdEvents());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdEventBloc, AdEventState>(
      builder: (context, state) {
        if (state is AdEventLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is HomeAdEventsLoaded) {
          final events = state.events;
          if (events.isEmpty) {
            return const Center(child: Text('No ads or events found.'));
          }
          // Styled horizontal card list (using design from UpcomingEventsSection)
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header with "See all"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Upcoming Events',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      letterSpacing: 0.1,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to all events page
                      context.go('/events');
                    },
                    child: const Text(
                      'See all >',
                      style: TextStyle(
                        color: Color(0xFFFF8C00),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: events.length > 5 ? 5 : events.length, // Show up to 5
                  padding: const EdgeInsets.only(right: 16),
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return Container(
                      width: 320,
                      margin: EdgeInsets.only(right: 16, left: index == 0 ? 0 : 0),
                      child: GestureDetector(
                        onTap: () {
                          // Navigate to event detail page
                          context.go('/ad_event/${event.adEventId}');
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            children: [
                              // Background Image
                              Container(
                                width: double.infinity,
                                height: double.infinity,
                                decoration: BoxDecoration(
                                  image: event.bannerImage != null
                                      ? DecorationImage(
                                          image: NetworkImage(event.bannerImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                  color: event.bannerImage == null ? Colors.grey[300] : null,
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
                              // Gradient Overlay
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.6),
                                    ],
                                    stops: const [0.0, 1.0],
                                  ),
                                ),
                              ),
                              // Title, Date, Location, View More button
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Title
                                      Text(
                                        event.title,
                                        style: const TextStyle(
                                          color: Color(0xFFFF8C00),
                                          fontSize: 24,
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
                                      const SizedBox(height: 12),
                                      // Date & Location
                                      Row(
                                        children: [
                                          if (event.startDate != null)
                                            Text(
                                              _formatDateRange(event.startDate, event.endDate),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                          if (event.startDate != null && event.location != null)
                                            const SizedBox(width: 10),
                                          if (event.location != null)
                                            Flexible(
                                              child: Text(
                                                event.location!,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.2,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 18),
                                      // View More button
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: Colors.black,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20, vertical: 10),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          elevation: 3,
                                        ),
                                        onPressed: () {
                                          // Navigate to event detail page
                                          context.go('/ad_event/${event.adEventId}');
                                        },
                                        child: const Text(
                                          'View More',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        } else if (state is AdEventEmpty) {
          return const Center(child: Text('No ads or events available.'));
        } else if (state is AdEventError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox.shrink();
      },
    );
  }
}

/// Helper to format date range as "05 - 07 November" etc.
String _formatDateRange(String? start, String? end) {
  if (start == null) return '';
  final startDate = DateTime.tryParse(start);
  final endDate = end != null ? DateTime.tryParse(end) : null;

  if (startDate == null) return '';
  if (endDate != null && endDate.isAfter(startDate)) {
    // e.g. 2025-11-05 to 2025-11-07
    final sameMonth = startDate.month == endDate.month;
    final month = _monthName(startDate.month);
    if (sameMonth) {
      return '${startDate.day.toString().padLeft(2, '0')} - ${endDate.day.toString().padLeft(2, '0')} $month';
    } else {
      // "05 Nov - 03 Dec"
      return '${startDate.day.toString().padLeft(2, '0')} ${_monthName(startDate.month)} - ${endDate.day.toString().padLeft(2, '0')} ${_monthName(endDate.month)}';
    }
  } else {
    return '${startDate.day.toString().padLeft(2, '0')} ${_monthName(startDate.month)}';
  }
}

String _monthName(int month) {
  const months = [
    '', // 0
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
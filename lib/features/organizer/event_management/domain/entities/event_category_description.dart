import 'package:eventhub/features/organizer/event_management/domain/entities/event_entity.dart';

/// A short starter description for each category. It is offered to the
/// organizer when they pick a category and can be edited freely.
extension EventCategoryDescription on EventCategory {
  String get suggestedDescription {
    switch (this) {
      case EventCategory.music:
        return 'Join us for an unforgettable night of live music, great '
            'performers and an electric crowd.';
      case EventCategory.technology:
        return 'Explore new ideas, tools and innovations with developers, '
            'founders and tech enthusiasts.';
      case EventCategory.business:
        return 'Learn from industry leaders, share insights and grow your '
            'business with like-minded professionals.';
      case EventCategory.arts:
        return 'Celebrate creativity and culture through art, performance '
            'and inspiring local talent.';
      case EventCategory.sports:
        return 'Get active and join a day of friendly competition, fitness '
            'and team spirit.';
      case EventCategory.food:
        return 'Taste delicious food and drinks, meet the makers and enjoy a '
            'feast for the senses.';
      case EventCategory.education:
        return 'Learn something new with expert-led sessions designed to '
            'build knowledge and skills.';
      case EventCategory.health:
        return 'Focus on your well-being with practical sessions on health, '
            'fitness and healthy living.';
      case EventCategory.networking:
        return 'Meet new people, exchange ideas and build connections that '
            'open doors.';
      case EventCategory.entertainment:
        return 'Come for a fun-filled event packed with entertainment for '
            'friends and family.';
      case EventCategory.workshop:
        return 'A hands-on workshop where you will learn by doing, guided by '
            'experienced trainers.';
      case EventCategory.conference:
        return 'Hear from inspiring speakers and take part in talks and '
            'discussions on the topics that matter.';
      case EventCategory.festival:
        return 'Celebrate with us at a lively festival of culture, food, music '
            'and community.';
      case EventCategory.charity:
        return 'Come together for a good cause. Every ticket helps support '
            'the people who need it most.';
      case EventCategory.other:
        return 'Join us for a special event. Come along, meet new people and '
            'enjoy the experience.';
    }
  }
}

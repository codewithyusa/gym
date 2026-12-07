import 'package:flutter/material.dart';

class GymClass {
  const GymClass(this.id, this.name, this.coach, this.weekday, this.time,
      this.minutes, this.spots, this.icon);

  final String id, name, coach, time;
  final int weekday, minutes, spots;
  final IconData icon;
}

// weekday: 1 = Monday ... 7 = Sunday
const gymClasses = <GymClass>[
  GymClass('yoga_mon', 'Yoga Flow', 'Selam Bekele', 1, '07:00', 60, 12,
      Icons.self_improvement_rounded),
  GymClass('hiit_mon', 'HIIT Blast', 'Dawit Alemu', 1, '18:00', 45, 15,
      Icons.local_fire_department_rounded),
  GymClass('box_tue', 'Boxing Basics', 'Yonas Tadesse', 2, '18:30', 60, 10,
      Icons.sports_mma_rounded),
  GymClass('spin_wed', 'Spin Ride', 'Hana Girma', 3, '07:00', 45, 14,
      Icons.pedal_bike_rounded),
  GymClass('circuit_wed', 'Strength Circuit', 'Dawit Alemu', 3, '18:00', 60,
      12, Icons.fitness_center_rounded),
  GymClass('zumba_thu', 'Zumba', 'Hana Girma', 4, '18:00', 50, 20,
      Icons.music_note_rounded),
  GymClass('yoga_fri', 'Yoga Flow', 'Selam Bekele', 5, '07:00', 60, 12,
      Icons.self_improvement_rounded),
  GymClass('hiit_sat', 'HIIT Blast', 'Dawit Alemu', 6, '09:00', 45, 15,
      Icons.local_fire_department_rounded),
  GymClass('mobility_sat', 'Mobility & Stretch', 'Selam Bekele', 6, '10:30',
      40, 15, Icons.accessibility_new_rounded),
  GymClass('spin_sun', 'Spin Ride', 'Hana Girma', 7, '10:00', 45, 14,
      Icons.pedal_bike_rounded),
];
import 'package:flutter/material.dart';

import '../models/exercise.dart';

/// Bundled exercise library (offline). Every exercise used by the 3-day
/// programme lives here.
class ExerciseLibrary {
  ExerciseLibrary._();

  static const List<Exercise> all = [
    // ── Legs / glutes ───────────────────────────────────────────────────────
    Exercise(
      id: 'goblet_squat',
      name: 'Goblet Squat',
      group: MuscleGroup.legs,
      primaryMuscles: ['Quadriceps', 'Glutes'],
      secondaryMuscles: ['Adductors', 'Core', 'Upper back'],
      equipment: 'Dumbbell or kettlebell',
      trackingType: TrackingType.weightReps,
      icon: Icons.accessibility_new,
      summary:
          'The best squat to learn first. Holding the weight in front keeps '
          'your chest up and teaches you to sit between your hips.',
      instructions: [
        'Hold one dumbbell vertically against your chest, both hands cupping the top end.',
        'Stand with feet shoulder-width apart, toes turned out slightly.',
        'Brace your stomach as if about to be poked, then break at the hips and knees together.',
        'Sit down between your heels, keeping your chest tall and elbows inside your knees.',
        'Go as deep as you can while your heels stay flat and back stays neutral.',
        'Drive through the whole foot to stand up, squeezing your glutes at the top.',
      ],
      tips: [
        'Push your knees out in the direction of your toes.',
        'Breathe in at the top, hold it on the way down, breathe out as you stand.',
      ],
      mistakes: [
        'Heels lifting off the floor.',
        'Knees caving inwards on the way up.',
        'Rounding the lower back at the bottom.',
      ],
      easierOption: 'Bodyweight box squat to a bench.',
    ),
    Exercise(
      id: 'romanian_deadlift',
      name: 'Romanian Deadlift',
      group: MuscleGroup.glutes,
      primaryMuscles: ['Hamstrings', 'Glutes'],
      secondaryMuscles: ['Lower back', 'Forearms', 'Trapezius'],
      equipment: 'Dumbbells or barbell',
      trackingType: TrackingType.weightReps,
      icon: Icons.sports_gymnastics,
      summary:
          'A hip-hinge that builds the back of your legs and teaches you to '
          'lift safely from the floor. Ask an instructor to check your form.',
      instructions: [
        'Stand tall holding the weights in front of your thighs, feet hip-width apart.',
        'Unlock your knees slightly — keep this small bend the whole time.',
        'Push your hips straight back as if closing a car door with your bum.',
        'Let the weights slide down close to your legs, keeping your back flat.',
        'Stop when you feel a strong stretch in your hamstrings (usually just below the knee).',
        'Drive your hips forward to stand tall, squeezing your glutes.',
      ],
      tips: [
        'Think "hips back", not "chest down".',
        'Keep your neck in line with your spine — look at the floor a few metres ahead.',
      ],
      mistakes: [
        'Rounding the back to reach lower.',
        'Turning it into a squat by bending the knees too much.',
        'Letting the weights drift away from the legs.',
      ],
      easierOption: 'Hip hinge with a broomstick along your spine.',
    ),
    Exercise(
      id: 'leg_press',
      name: 'Leg Press',
      group: MuscleGroup.legs,
      primaryMuscles: ['Quadriceps', 'Glutes'],
      secondaryMuscles: ['Hamstrings', 'Adductors'],
      equipment: 'Leg press machine',
      trackingType: TrackingType.weightReps,
      icon: Icons.airline_seat_legroom_extra,
      summary:
          'A machine-supported leg exercise that lets you train hard without '
          'needing to balance a weight.',
      instructions: [
        'Sit with your back and head flat against the pad.',
        'Place feet shoulder-width apart in the middle of the platform.',
        'Release the safety handles and lower the platform under control.',
        'Bend your knees to about 90°, without letting your lower back peel off the seat.',
        'Press through your heels and mid-foot back to the start.',
        'Stop just short of locking your knees.',
      ],
      tips: [
        'Keep your knees in line with your toes.',
        'Grip the side handles to keep your hips pinned down.',
      ],
      mistakes: [
        'Locking the knees out hard at the top.',
        'Lowering so deep the hips curl off the seat.',
      ],
      incrementKg: 5,
    ),
    Exercise(
      id: 'split_squat',
      name: 'Dumbbell Split Squat',
      group: MuscleGroup.legs,
      primaryMuscles: ['Quadriceps', 'Glutes'],
      secondaryMuscles: ['Adductors', 'Core'],
      equipment: 'Dumbbells (optional)',
      trackingType: TrackingType.weightReps,
      icon: Icons.directions_walk,
      summary:
          'A stationary lunge that builds single-leg strength and balance. '
          'Reps are per leg.',
      instructions: [
        'Take a long step forward so you are in a split stance, back heel raised.',
        'Hold dumbbells by your sides (or start with bodyweight).',
        'Lower straight down until the back knee is just above the floor.',
        'Keep your torso tall and front heel planted.',
        'Push through the front foot to rise. Finish all reps, then switch legs.',
      ],
      tips: [
        'Think "elevator down", not "forward".',
        'Hold onto a rack with one hand if balance is tricky.',
      ],
      mistakes: [
        'Stance too narrow, like walking on a tightrope.',
        'Front heel lifting off the floor.',
      ],
      easierOption: 'Bodyweight split squat holding a rack for balance.',
    ),
    Exercise(
      id: 'glute_bridge',
      name: 'Glute Bridge',
      group: MuscleGroup.glutes,
      primaryMuscles: ['Glutes'],
      secondaryMuscles: ['Hamstrings', 'Core'],
      equipment: 'Mat (dumbbell optional)',
      trackingType: TrackingType.weightReps,
      icon: Icons.airline_seat_flat_angled,
      summary:
          'Strengthens your glutes and helps protect your lower back. Add a '
          'dumbbell on your hips once 15 reps feel easy.',
      instructions: [
        'Lie on your back, knees bent, feet flat and hip-width apart.',
        'Rest a dumbbell across your hip bones if using weight.',
        'Tuck your ribs down and press your lower back gently into the floor.',
        'Drive through your heels to lift your hips until knees, hips and shoulders line up.',
        'Squeeze your glutes hard for one second at the top.',
        'Lower slowly back to the floor.',
      ],
      tips: ['Enter 0 kg when doing bodyweight only.'],
      mistakes: [
        'Arching the lower back instead of using the glutes.',
        'Pushing through the toes.',
      ],
    ),

    // ── Chest / shoulders / arms ───────────────────────────────────────────
    Exercise(
      id: 'db_bench_press',
      name: 'Dumbbell Bench Press',
      group: MuscleGroup.chest,
      primaryMuscles: ['Chest'],
      secondaryMuscles: ['Front shoulders', 'Triceps'],
      equipment: 'Dumbbells and flat bench',
      trackingType: TrackingType.weightReps,
      icon: Icons.fitness_center,
      summary:
          'Main upper-body push of the programme. Dumbbells let each arm work '
          'independently and are safer to bail from than a barbell.',
      instructions: [
        'Sit on the bench with the dumbbells on your thighs.',
        'Lie back, using your knees to help kick the weights up over your chest.',
        'Plant your feet, squeeze your shoulder blades together and down.',
        'Lower the dumbbells to the sides of your chest, elbows about 45° from your body.',
        'Press up and slightly in until your arms are straight.',
        'Finish the set by bringing the weights back to your thighs as you sit up.',
      ],
      tips: [
        'Keep wrists stacked over elbows.',
        'Control the lowering — about two seconds down.',
      ],
      mistakes: [
        'Flaring elbows straight out to 90°.',
        'Bouncing the weights off the chest.',
        'Lifting your hips off the bench.',
      ],
      easierOption: 'Push-ups on an incline (hands on a bench).',
    ),
    Exercise(
      id: 'incline_db_press',
      name: 'Incline Dumbbell Press',
      group: MuscleGroup.chest,
      primaryMuscles: ['Upper chest'],
      secondaryMuscles: ['Front shoulders', 'Triceps'],
      equipment: 'Dumbbells and adjustable bench',
      trackingType: TrackingType.weightReps,
      icon: Icons.fitness_center,
      summary: 'A press on a slight incline that builds the upper chest.',
      instructions: [
        'Set the bench to a low incline (around 30°).',
        'Kick the dumbbells up and set your shoulder blades back and down.',
        'Lower to the upper chest with elbows tucked about 45°.',
        'Press back up until arms are straight above your shoulders.',
      ],
      tips: ['A lower incline keeps more work on the chest.'],
      mistakes: [
        'Setting the bench too steep — it becomes a shoulder press.',
        'Shortening the range of motion.',
      ],
    ),
    Exercise(
      id: 'push_up',
      name: 'Push-up',
      group: MuscleGroup.chest,
      primaryMuscles: ['Chest', 'Triceps'],
      secondaryMuscles: ['Front shoulders', 'Core'],
      equipment: 'Bodyweight',
      trackingType: TrackingType.reps,
      icon: Icons.sports_martial_arts,
      summary:
          'A bodyweight press that also trains your core. Use hands on a bench '
          'if full push-ups are not possible yet.',
      instructions: [
        'Place hands slightly wider than shoulders, body in a straight plank line.',
        'Brace your core and squeeze your glutes.',
        'Lower your chest towards the floor, elbows about 45° from your body.',
        'Push the floor away to return to the top.',
      ],
      tips: [
        'Elevate your hands on a bench to make it easier; raise your feet to make it harder.',
      ],
      mistakes: [
        'Hips sagging towards the floor.',
        'Only moving the head, not the chest.',
      ],
      easierOption: 'Incline push-up with hands on a bench.',
    ),
    Exercise(
      id: 'db_shoulder_press',
      name: 'Seated Dumbbell Shoulder Press',
      group: MuscleGroup.shoulders,
      primaryMuscles: ['Shoulders'],
      secondaryMuscles: ['Triceps', 'Upper chest'],
      equipment: 'Dumbbells and upright bench',
      trackingType: TrackingType.weightReps,
      icon: Icons.unfold_more_double,
      summary: 'Builds strong, stable shoulders with back support.',
      instructions: [
        'Sit on an upright bench with your back against the pad.',
        'Bring the dumbbells to shoulder height, palms facing forward.',
        'Brace your core and press the weights overhead until arms are straight.',
        'Lower slowly back to shoulder height.',
      ],
      tips: ['Keep your ribs down — avoid leaning back.'],
      mistakes: [
        'Over-arching the lower back.',
        'Clanking dumbbells together at the top.',
      ],
    ),
    Exercise(
      id: 'db_curl',
      name: 'Dumbbell Biceps Curl',
      group: MuscleGroup.arms,
      primaryMuscles: ['Biceps'],
      secondaryMuscles: ['Forearms'],
      equipment: 'Dumbbells',
      trackingType: TrackingType.weightReps,
      icon: Icons.sports_handball,
      summary: 'Simple arm accessory to finish Workout C.',
      instructions: [
        'Stand tall with dumbbells at your sides, palms facing forward.',
        'Keep elbows pinned to your sides.',
        'Curl the weights up towards your shoulders.',
        'Squeeze, then lower slowly over about two seconds.',
      ],
      tips: ['If you have to swing, the weight is too heavy.'],
      mistakes: ['Swinging the body.', 'Elbows drifting forward.'],
    ),
    Exercise(
      id: 'triceps_pushdown',
      name: 'Cable Triceps Pushdown',
      group: MuscleGroup.arms,
      primaryMuscles: ['Triceps'],
      secondaryMuscles: [],
      equipment: 'Cable machine with rope or bar',
      trackingType: TrackingType.weightReps,
      icon: Icons.south,
      summary: 'Isolates the back of the arm.',
      instructions: [
        'Set the pulley high and hold the attachment with elbows at your sides.',
        'Push down until your arms are fully straight.',
        'Pause, then let the handle rise until forearms are about parallel to the floor.',
      ],
      tips: ['Only your forearms should move.'],
      mistakes: ['Leaning over the cable and using bodyweight.'],
    ),

    // ── Back ────────────────────────────────────────────────────────────────
    Exercise(
      id: 'seated_cable_row',
      name: 'Seated Cable Row',
      group: MuscleGroup.back,
      primaryMuscles: ['Mid back', 'Lats'],
      secondaryMuscles: ['Rear shoulders', 'Biceps'],
      equipment: 'Cable row machine',
      trackingType: TrackingType.weightReps,
      icon: Icons.rowing,
      summary:
          'Balances out all the pressing and builds good posture. Your first '
          'back exercise to master.',
      instructions: [
        'Sit with feet on the platform and knees slightly bent.',
        'Grab the handle and sit tall, chest up, arms straight.',
        'Pull the handle to your lower ribs, driving your elbows back.',
        'Squeeze your shoulder blades together for a second.',
        'Let your arms straighten under control, feeling a stretch across your back.',
      ],
      tips: ['Keep your torso still — no rocking back and forth.'],
      mistakes: [
        'Using your lower back to yank the weight.',
        'Shrugging shoulders up to your ears.',
      ],
    ),
    Exercise(
      id: 'lat_pulldown',
      name: 'Lat Pulldown',
      group: MuscleGroup.back,
      primaryMuscles: ['Lats'],
      secondaryMuscles: ['Biceps', 'Rear shoulders', 'Mid back'],
      equipment: 'Lat pulldown machine',
      trackingType: TrackingType.weightReps,
      icon: Icons.vertical_align_bottom,
      summary: 'Builds the width of your back and prepares you for pull-ups.',
      instructions: [
        'Adjust the thigh pad so your legs are locked in.',
        'Grip the bar slightly wider than shoulder-width.',
        'Lean back slightly and pull the bar to your upper chest.',
        'Drive your elbows down towards your back pockets.',
        'Control the bar back up until your arms are straight.',
      ],
      tips: ['Lead with your elbows, not your hands.'],
      mistakes: [
        'Pulling the bar behind the neck.',
        'Leaning far back and turning it into a row.',
      ],
    ),
    Exercise(
      id: 'one_arm_db_row',
      name: 'One-Arm Dumbbell Row',
      group: MuscleGroup.back,
      primaryMuscles: ['Lats', 'Mid back'],
      secondaryMuscles: ['Biceps', 'Rear shoulders', 'Core'],
      equipment: 'Dumbbell and flat bench',
      trackingType: TrackingType.weightReps,
      icon: Icons.rowing,
      summary: 'A supported row that trains each side of your back. Reps are per arm.',
      instructions: [
        'Place one knee and the same-side hand on a bench, back flat.',
        'Hold a dumbbell in the other hand, arm hanging straight.',
        'Row the dumbbell towards your hip, keeping the elbow close.',
        'Pause at the top, then lower under control. Finish reps then switch sides.',
      ],
      tips: ['Imagine starting a lawnmower — pull to the hip, not the shoulder.'],
      mistakes: ['Twisting the torso to lift the weight.'],
    ),

    // ── Core ────────────────────────────────────────────────────────────────
    Exercise(
      id: 'plank',
      name: 'Plank',
      group: MuscleGroup.core,
      primaryMuscles: ['Abdominals', 'Deep core'],
      secondaryMuscles: ['Shoulders', 'Glutes'],
      equipment: 'Mat',
      trackingType: TrackingType.time,
      icon: Icons.horizontal_rule,
      summary: 'Teaches you to brace — a skill you use in every lift.',
      instructions: [
        'Place forearms on the floor, elbows under shoulders.',
        'Step your feet back so your body forms a straight line.',
        'Squeeze your glutes and pull your belly button in.',
        'Breathe steadily and hold for the target time.',
      ],
      tips: ['Quality over time — stop when your hips start to sag.'],
      mistakes: ['Hips too high or sagging.', 'Holding your breath.'],
      easierOption: 'Plank from your knees.',
    ),
    Exercise(
      id: 'dead_bug',
      name: 'Dead Bug',
      group: MuscleGroup.core,
      primaryMuscles: ['Abdominals', 'Deep core'],
      secondaryMuscles: ['Hip flexors'],
      equipment: 'Mat',
      trackingType: TrackingType.reps,
      icon: Icons.pest_control,
      summary: 'Slow, controlled core work that protects your lower back. Reps are per side.',
      instructions: [
        'Lie on your back, arms pointing at the ceiling, knees bent at 90° over hips.',
        'Press your lower back gently into the floor.',
        'Slowly lower your opposite arm and leg towards the floor.',
        'Return to the start and repeat on the other side.',
      ],
      tips: ['Move slowly; breathe out as you extend.'],
      mistakes: ['Lower back arching off the floor.'],
    ),
  ];

  static final Map<String, Exercise> _byId = {for (final e in all) e.id: e};

  static Exercise byId(String id) => _byId[id]!;
}

import 'diagnostic_question.dart';

class DiagnosticQuestionBank {
  static const List<DiagnosticQuestion> questions = [
    DiagnosticQuestion(
      id: 'vectors_1',
      conceptId: 'vectors',
      question: 'A 10 N force acts at 60 degrees above the horizontal. What is its horizontal component?',
      options: ['5 N', '8.66 N', '10 N', '20 N'],
      correctAnswerIndex: 0,
      explanation: '10 cos(60 degrees) = 5 N.',
    ),
    DiagnosticQuestion(
      id: 'vectors_2',
      conceptId: 'vectors',
      question: 'A vector has components 3 units east and 4 units north. What is its magnitude?',
      options: ['7 units', '1 unit', '5 units', '12 units'],
      correctAnswerIndex: 2,
      explanation: 'sqrt(3^2 + 4^2) = 5.',
    ),
    DiagnosticQuestion(
      id: 'fbd_1',
      conceptId: 'free_body_diagrams',
      question:
          'A book rests on a horizontal table. Which forces act on the book?',
      options: [
        'Only gravity',
        'Gravity and normal force',
        'Gravity and friction',
        'Only normal force',
      ],
      correctAnswerIndex: 1,
      explanation:
          'Gravity acts downward and the table exerts an upward normal force.',
    ),
    DiagnosticQuestion(
      id: 'fbd_2',
      conceptId: 'free_body_diagrams',
      question: 'A box slides right across a rough horizontal floor after being pushed and released. Which horizontal force acts on it?',
      options: [
        'Normal force to the right',
        'Gravity to the left',
        'Kinetic friction to the left',
        'An applied force to the right',
      ],
      correctAnswerIndex: 2,
      explanation: 'Kinetic friction opposes the sliding motion.',
    ),
    DiagnosticQuestion(
      id: 'newton_1',
      conceptId: 'newtons_second_law',
      question: 'A 4 kg object experiences a net force of 20 N. What is its acceleration?',
      options: ['80 m/s^2', '5 m/s^2', '16 m/s^2', '0.2 m/s^2'],
      correctAnswerIndex: 1,
      explanation: 'a = F/m = 20/4 = 5 m/s^2.',
    ),
    DiagnosticQuestion(
      id: 'newton_2',
      conceptId: 'newtons_second_law',
      question: 'A 3 kg object accelerates at 2 m/s^2. What is its net force?',
      options: ['1.5 N', '5 N', '6 N', '9 N'],
      correctAnswerIndex: 2,
      explanation: 'F = ma = 3 * 2 = 6 N.',
    ),
    DiagnosticQuestion(
      id: 'friction_1',
      conceptId: 'friction',
      question: 'A 10 kg box slides across a horizontal floor with coefficient of kinetic friction 0.2. Use g = 10 m/s^2. What is the friction force?',
      options: ['2 N', '10 N', '20 N', '50 N'],
      correctAnswerIndex: 2,
      explanation: 'Friction = 0.2 * 100 = 20 N.',
    ),
    DiagnosticQuestion(
      id: 'friction_2',
      conceptId: 'friction',
      question: 'A box stays at rest under a 5 N horizontal force. Maximum static friction is 12 N. What is the actual friction?',
      options: ['0 N', '5 N', '7 N', '12 N'],
      correctAnswerIndex: 1,
      explanation: 'Static friction balances the applied force: 5 N.',
    ),
    DiagnosticQuestion(
      id: 'circular_1',
      conceptId: 'circular_motion',
      question: 'An object moves at 6 m/s in a circle of radius 3 m. What is its centripetal acceleration?',
      options: ['2 m/s^2', '9 m/s^2', '12 m/s^2', '18 m/s^2'],
      correctAnswerIndex: 2,
      explanation: 'a = v^2/r = 36/3 = 12 m/s^2.',
    ),
    DiagnosticQuestion(
      id: 'circular_2',
      conceptId: 'circular_motion',
      question: 'A car moves around a flat circular track at constant speed. What is the direction of its net horizontal force?',
      options: [
        'Forward along the motion',
        'Outward from the center',
        'Toward the center',
        'There is no net force',
      ],
      correctAnswerIndex: 2,
      explanation: 'Net horizontal force points toward the center.',
    ),
    DiagnosticQuestion(
      id: 'gravity_1',
      conceptId: 'gravitation',
      question: 'If the distance between two point masses doubles, how does gravitational force change?',
      options: [
        'It doubles',
        'It becomes half',
        'It becomes one-fourth',
        'It becomes four times larger',
      ],
      correctAnswerIndex: 2,
      explanation: 'Gravitational force follows an inverse-square law.',
    ),
    DiagnosticQuestion(
      id: 'gravity_2',
      conceptId: 'gravitation',
      question: 'A satellite moves in a circular orbit around Earth. What provides its centripetal force?',
      options: [
        'Gravity',
        'Air resistance',
        'An outward centrifugal force',
        'The satellite engine',
      ],
      correctAnswerIndex: 0,
      explanation: 'Gravity provides the inward net force.',
    ),
  ];

  static List<DiagnosticQuestion> getQuestionsForConcept(String conceptId) {
    return questions
        .where((question) => question.conceptId == conceptId)
        .toList();
  }

  static DiagnosticQuestion? getQuestionById(String id) {
    for (final question in questions) {
      if (question.id == id) return question;
    }
    return null;
  }
}

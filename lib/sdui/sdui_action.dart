/// What a tap does, straight from the payload: `{ "type": "navigate", "to": "/loan/apply" }`.
/// The app decides what each type means; unknown types are passed on as they are.
class SduiAction {
  const SduiAction({required this.type, this.to = '', this.data = const {}});

  final String type;
  final String to;

  /// Extra values sent with the action, such as a submitted form's fields.
  final Map<String, Object?> data;

  static SduiAction? fromJson(Object? json) {
    if (json is! Map) return null;
    final type = json['type'];
    final to = json['to'];
    return SduiAction(type: type is String ? type : '?', to: to is String ? to : '');
  }

  SduiAction copyWith({Map<String, Object?>? data}) => SduiAction(type: type, to: to, data: data ?? this.data);
}

typedef SduiActionHandler = void Function(SduiAction action);

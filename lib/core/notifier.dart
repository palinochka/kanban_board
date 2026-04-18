mixin Notifier {
  void onChange() {}
}

class Observable {
  final _notifiers = <Notifier>[];

  List<Notifier> get notifiers => _notifiers;

  void addNotifier(Notifier notifier) {
    _notifiers.add(notifier);
  }

  void removeNotifier(Notifier notifier) {
    _notifiers.remove(notifier);
  }

  void notify() {
    for (var notifier in _notifiers) {
      notifier.onChange();
    }
  }
}
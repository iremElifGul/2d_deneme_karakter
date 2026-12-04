enum LayerType {
  hairBack(0, 'hairBack'),
  body(1, 'body'),
  underwear(2, 'underwear'),
  faceShape(3, 'faceShape'),
  eyes(4, 'eyes'),
  eyebrows(5, 'eyebrows'),
  nose(6, 'nose'),
  lips(7, 'lips'),
  makeup(8, 'makeup'),
  bottom(9, 'bottom'),
  top(10, 'top'),
  dress(11, 'dress'),
  shoes(12, 'shoes'),
  hairFront(13, 'hairFront'),
  accessory(14, 'accessory');

  const LayerType(this.zIndex, this.key);

  final int zIndex;
  final String key;

  static LayerType fromKey(String key) {
    return LayerType.values.firstWhere(
      (e) => e.key == key,
      orElse: () => LayerType.accessory,
    );
  }

  /// Layers ordered strictly by ascending zIndex for Stack rendering.
  static List<LayerType> get ordered =>
      List<LayerType>.from(LayerType.values)..sort((a, b) => a.zIndex.compareTo(b.zIndex));

  bool get isFaceLayer => const {
        LayerType.faceShape,
        LayerType.eyes,
        LayerType.eyebrows,
        LayerType.nose,
        LayerType.lips,
        LayerType.makeup,
      }.contains(this);
}

enum Expression {
  neutral('neutral'),
  happy('happy'),
  sad('sad'),
  angry('angry'),
  surprised('surprised'),
  flirty('flirty');

  const Expression(this.key);
  final String key;

  static Expression fromKey(String? key) {
    if (key == null) return Expression.neutral;
    return Expression.values.firstWhere(
      (e) => e.key == key,
      orElse: () => Expression.neutral,
    );
  }
}

enum StyleTag {
  classic('classic', 'Klasik'),
  bold('bold', 'Cesur'),
  romantic('romantic', 'Romantik'),
  edgy('edgy', 'Asi'),
  minimal('minimal', 'Minimal');

  const StyleTag(this.key, this.labelTr);
  final String key;
  final String labelTr;

  static StyleTag fromKey(String key) {
    return StyleTag.values.firstWhere(
      (e) => e.key == key,
      orElse: () => StyleTag.classic,
    );
  }
}

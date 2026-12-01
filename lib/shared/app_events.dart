import 'package:flutter/foundation.dart';

/// Revisão das notificações: incrementa quando algo muda em outra tela
/// (ex.: "Marcar lidas"). A Home atualiza o sino ao ouvir.
final ValueNotifier<int> notificationRevision = ValueNotifier<int>(0);

/// Revisão das trocas: incrementa quando uma troca é criada/cancelada.
/// A aba Trocas recarrega ao ouvir e quando volta a ser exibida.
final ValueNotifier<int> swapRevision = ValueNotifier<int>(0);

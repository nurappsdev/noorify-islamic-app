import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('auth feature follows clean architecture folders only', () {
    final requiredFiles = [
      'lib/features/auth/data/services/auth_service.dart',
      'lib/features/auth/data/models/user_model.dart',
      'lib/features/auth/data/repositories/auth_repository_impl.dart',
      'lib/features/auth/domain/entities/user_entity.dart',
      'lib/features/auth/domain/repositories/auth_repository.dart',
      'lib/features/auth/domain/usecases/sign_in_usecase.dart',
      'lib/features/auth/domain/usecases/sign_up_usecase.dart',
      'lib/features/auth/presentation/providers/sign_in_provider.dart',
      'lib/features/auth/presentation/providers/sign_up_provider.dart',
      'lib/features/auth/presentation/screens/signin_screen.dart',
      'lib/features/auth/presentation/screens/signup_screen.dart',
      'lib/features/auth/presentation/screens/email_verification_screen.dart',
      'lib/features/auth/presentation/widgets/auth_button.dart',
    ];

    for (final path in requiredFiles) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }

    final removedFolders = [
      'lib/features/auth/providers',
      'lib/features/auth/screens',
      'lib/features/auth/services',
      'lib/features/auth/utils',
      'lib/features/auth/presentation/utils',
    ];

    for (final path in removedFolders) {
      expect(Directory(path).existsSync(), isFalse, reason: path);
    }
  });
}

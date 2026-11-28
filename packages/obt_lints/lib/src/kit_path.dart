bool isKitLintExempt(String path) =>
    !path.replaceAll(r'\', '/').contains('/lib/features/');

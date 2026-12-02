import 'package:arcade_de_bolsillo/vista_android.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('insertarPuente pone el script justo después de <head>', () {
    final r = insertarPuente('<html><head><title>x</title></head></html>', 'var a=1;');
    expect(r, '<html><head><script>var a=1;</script><title>x</title></head></html>');
  });

  test('insertarPuente escapa </ para que un dato no cierre el <script>', () {
    final r = insertarPuente('<head></head>', 'var s="</script><b>";');
    expect(r.contains('</script><b>'), isFalse);
    expect(r, contains(r'<\/script><b>'));
  });

  test('sin <head> el script va al principio', () {
    expect(insertarPuente('<p>hola</p>', 'x()'), '<script>x()</script><p>hola</p>');
  });
}

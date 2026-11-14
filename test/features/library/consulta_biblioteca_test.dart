// Reglas puras de los filtros de la Biblioteca: rangos, atajos y textos.
import 'package:book_reader/core/formats/formato_libro.dart';
import 'package:book_reader/features/library/domain/consulta_biblioteca.dart';
import 'package:book_reader/features/library/presentation/filtro_biblioteca.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RangoDias', () {
    test('solo cuenta el día y el fin exclusivo es la medianoche '
        'siguiente', () {
      final rango = RangoDias(
        DateTime(2026, 3, 1, 15, 30),
        DateTime(2026, 3, 31, 8),
      );
      expect(rango.inicio, DateTime(2026, 3, 1));
      expect(rango.fin, DateTime(2026, 3, 31));
      expect(rango.finExclusivo, DateTime(2026, 4, 1));
    });

    test('el fin no puede ser anterior al inicio', () {
      expect(
        () => RangoDias(DateTime(2026, 3, 2), DateTime(2026, 3, 1)),
        throwsArgumentError,
      );
    });
  });

  group('atajos', () {
    final hoy = DateTime(2026, 11, 13, 18, 45);

    test('últimos 7 y 30 días incluyen hoy', () {
      expect(
        AtajoFecha.ultimos7.rango(hoy),
        RangoDias(DateTime(2026, 11, 7), DateTime(2026, 11, 13)),
      );
      expect(
        AtajoFecha.ultimos30.rango(hoy),
        RangoDias(DateTime(2026, 10, 15), DateTime(2026, 11, 13)),
      );
    });

    test('este año va del 1 de enero a hoy', () {
      expect(
        AtajoFecha.esteAnio.rango(hoy),
        RangoDias(DateTime(2026), DateTime(2026, 11, 13)),
      );
    });

    test('cruzan bien el cambio de año', () {
      expect(
        AtajoFecha.ultimos7.rango(DateTime(2026, 1, 3)),
        RangoDias(DateTime(2025, 12, 28), DateTime(2026, 1, 3)),
      );
    });

    test('un filtro con atajo se recalcula con la fecha de cada día', () {
      final filtro = FiltroBiblioteca(
        fechas: FiltroFechas(atajo: AtajoFecha.ultimos7),
      );
      expect(
        filtro.consulta(DateTime(2026, 11, 13)).rango,
        isNot(filtro.consulta(DateTime(2026, 11, 14)).rango),
      );
    });
  });

  test('un filtro de fechas lleva un atajo o un rango, no los dos', () {
    expect(FiltroFechas.new, throwsArgumentError);
    expect(
      () => FiltroFechas(
        atajo: AtajoFecha.esteAnio,
        rango: RangoDias(DateTime(2026), DateTime(2026)),
      ),
      throwsArgumentError,
    );
  });

  group('describirRango', () {
    String rango(DateTime a, DateTime b) => describirRango(RangoDias(a, b));

    test('meses completos', () {
      expect(rango(DateTime(2026, 1, 1), DateTime(2026, 12, 31)), '2026');
      expect(rango(DateTime(2026, 3, 1), DateTime(2026, 3, 31)), 'Mar 2026');
      expect(
        rango(DateTime(2026, 1, 1), DateTime(2026, 3, 31)),
        'Ene–Mar 2026',
      );
      expect(
        rango(DateTime(2025, 12, 1), DateTime(2026, 2, 28)),
        'Dic 2025–Feb 2026',
      );
      // Año bisiesto.
      expect(rango(DateTime(2028, 2, 1), DateTime(2028, 2, 29)), 'Feb 2028');
    });

    test('días sueltos', () {
      expect(rango(DateTime(2026, 3, 5), DateTime(2026, 3, 5)), '5 mar 2026');
      expect(
        rango(DateTime(2026, 1, 5), DateTime(2026, 3, 20)),
        '5 ene – 20 mar 2026',
      );
      expect(
        rango(DateTime(2025, 12, 5), DateTime(2026, 2, 20)),
        '5 dic 2025 – 20 feb 2026',
      );
    });
  });

  test('describirFechas nombra el campo salvo la fecha añadido', () {
    final marzo = RangoDias(DateTime(2026, 3, 1), DateTime(2026, 3, 31));
    expect(
      describirFechas(FiltroFechas(atajo: AtajoFecha.ultimos7)),
      'Últimos 7 días',
    );
    expect(
      describirFechas(FiltroFechas(campo: CampoFecha.modificado, rango: marzo)),
      'Modificado: Mar 2026',
    );
    expect(
      describirFechas(
        FiltroFechas(
          campo: CampoFecha.ultimoAbierto,
          atajo: AtajoFecha.esteAnio,
        ),
      ),
      'Abierto: Este año',
    );
  });

  test('describirFormatos ordena y abrevia a partir de tres', () {
    expect(
      describirFormatos({FormatoLibro.pdf, FormatoLibro.epub}),
      'EPUB, PDF',
    );
    expect(
      describirFormatos({
        FormatoLibro.epub,
        FormatoLibro.pdf,
        FormatoLibro.mobi,
        FormatoLibro.txt,
        FormatoLibro.cbz,
      }),
      endsWith('+2'),
    );
  });

  test('cuenta los filtros activos', () {
    expect(const FiltroBiblioteca().filtrosActivos, 0);
    expect(
      FiltroBiblioteca(
        formatos: const {FormatoLibro.pdf},
        fechas: FiltroFechas(atajo: AtajoFecha.esteAnio),
      ).filtrosActivos,
      2,
    );
  });

  test('dos consultas iguales son iguales aunque cambie el orden del '
      'conjunto', () {
    expect(
      const ConsultaBiblioteca(formatos: {FormatoLibro.pdf, FormatoLibro.epub}),
      const ConsultaBiblioteca(formatos: {FormatoLibro.epub, FormatoLibro.pdf}),
    );
  });
}

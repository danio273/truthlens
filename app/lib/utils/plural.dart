import 'package:intl/intl.dart';

String sourcesLabel(int count) => Intl.plural(
      count,
      one: '$count źródło',
      few: '$count źródła',
      many: '$count źródeł',
      other: '$count źródła',
      locale: 'pl',
    );

String commentsLabel(int count) => Intl.plural(
      count,
      one: '$count komentarz',
      few: '$count komentarze',
      many: '$count komentarzy',
      other: '$count komentarza',
      locale: 'pl',
    );

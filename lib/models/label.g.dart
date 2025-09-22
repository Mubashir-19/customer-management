// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'label.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetLabelCollection on Isar {
  IsarCollection<Label> get labels => this.collection();
}

const LabelSchema = CollectionSchema(
  name: r'Label',
  id: -2529348934070891046,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'dailyDaysOfWeek': PropertySchema(
      id: 1,
      name: r'dailyDaysOfWeek',
      type: IsarType.longList,
    ),
    r'dailyTimeMinutes': PropertySchema(
      id: 2,
      name: r'dailyTimeMinutes',
      type: IsarType.long,
    ),
    r'defaultExtras': PropertySchema(
      id: 3,
      name: r'defaultExtras',
      type: IsarType.objectList,
      target: r'OrderExtra',
    ),
    r'labelId': PropertySchema(
      id: 4,
      name: r'labelId',
      type: IsarType.string,
    ),
    r'name': PropertySchema(
      id: 5,
      name: r'name',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 6,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _labelEstimateSize,
  serialize: _labelSerialize,
  deserialize: _labelDeserialize,
  deserializeProp: _labelDeserializeProp,
  idName: r'id',
  indexes: {
    r'labelId': IndexSchema(
      id: -900959018140911029,
      name: r'labelId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'labelId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {r'OrderExtra': OrderExtraSchema},
  getId: _labelGetId,
  getLinks: _labelGetLinks,
  attach: _labelAttach,
  version: '3.1.0+1',
);

int _labelEstimateSize(
  Label object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.dailyDaysOfWeek.length * 8;
  bytesCount += 3 + object.defaultExtras.length * 3;
  {
    final offsets = allOffsets[OrderExtra]!;
    for (var i = 0; i < object.defaultExtras.length; i++) {
      final value = object.defaultExtras[i];
      bytesCount += OrderExtraSchema.estimateSize(value, offsets, allOffsets);
    }
  }
  bytesCount += 3 + object.labelId.length * 3;
  bytesCount += 3 + object.name.length * 3;
  return bytesCount;
}

void _labelSerialize(
  Label object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeLongList(offsets[1], object.dailyDaysOfWeek);
  writer.writeLong(offsets[2], object.dailyTimeMinutes);
  writer.writeObjectList<OrderExtra>(
    offsets[3],
    allOffsets,
    OrderExtraSchema.serialize,
    object.defaultExtras,
  );
  writer.writeString(offsets[4], object.labelId);
  writer.writeString(offsets[5], object.name);
  writer.writeDateTime(offsets[6], object.updatedAt);
}

Label _labelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Label(
    createdAt: reader.readDateTime(offsets[0]),
    dailyDaysOfWeek:
        reader.readLongList(offsets[1]) ?? const [1, 2, 3, 4, 5, 6, 7],
    dailyTimeMinutes: reader.readLongOrNull(offsets[2]) ?? 660,
    defaultExtras: reader.readObjectList<OrderExtra>(
          offsets[3],
          OrderExtraSchema.deserialize,
          allOffsets,
          OrderExtra(),
        ) ??
        const [],
    labelId: reader.readString(offsets[4]),
    name: reader.readString(offsets[5]),
    updatedAt: reader.readDateTime(offsets[6]),
  );
  object.id = id;
  return object;
}

P _labelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readLongList(offset) ?? const [1, 2, 3, 4, 5, 6, 7]) as P;
    case 2:
      return (reader.readLongOrNull(offset) ?? 660) as P;
    case 3:
      return (reader.readObjectList<OrderExtra>(
            offset,
            OrderExtraSchema.deserialize,
            allOffsets,
            OrderExtra(),
          ) ??
          const []) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _labelGetId(Label object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _labelGetLinks(Label object) {
  return [];
}

void _labelAttach(IsarCollection<dynamic> col, Id id, Label object) {
  object.id = id;
}

extension LabelByIndex on IsarCollection<Label> {
  Future<Label?> getByLabelId(String labelId) {
    return getByIndex(r'labelId', [labelId]);
  }

  Label? getByLabelIdSync(String labelId) {
    return getByIndexSync(r'labelId', [labelId]);
  }

  Future<bool> deleteByLabelId(String labelId) {
    return deleteByIndex(r'labelId', [labelId]);
  }

  bool deleteByLabelIdSync(String labelId) {
    return deleteByIndexSync(r'labelId', [labelId]);
  }

  Future<List<Label?>> getAllByLabelId(List<String> labelIdValues) {
    final values = labelIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'labelId', values);
  }

  List<Label?> getAllByLabelIdSync(List<String> labelIdValues) {
    final values = labelIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'labelId', values);
  }

  Future<int> deleteAllByLabelId(List<String> labelIdValues) {
    final values = labelIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'labelId', values);
  }

  int deleteAllByLabelIdSync(List<String> labelIdValues) {
    final values = labelIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'labelId', values);
  }

  Future<Id> putByLabelId(Label object) {
    return putByIndex(r'labelId', object);
  }

  Id putByLabelIdSync(Label object, {bool saveLinks = true}) {
    return putByIndexSync(r'labelId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByLabelId(List<Label> objects) {
    return putAllByIndex(r'labelId', objects);
  }

  List<Id> putAllByLabelIdSync(List<Label> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'labelId', objects, saveLinks: saveLinks);
  }
}

extension LabelQueryWhereSort on QueryBuilder<Label, Label, QWhere> {
  QueryBuilder<Label, Label, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension LabelQueryWhere on QueryBuilder<Label, Label, QWhereClause> {
  QueryBuilder<Label, Label, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Label, Label, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Label, Label, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Label, Label, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterWhereClause> labelIdEqualTo(String labelId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'labelId',
        value: [labelId],
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterWhereClause> labelIdNotEqualTo(
      String labelId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labelId',
              lower: [],
              upper: [labelId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labelId',
              lower: [labelId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labelId',
              lower: [labelId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'labelId',
              lower: [],
              upper: [labelId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension LabelQueryFilter on QueryBuilder<Label, Label, QFilterCondition> {
  QueryBuilder<Label, Label, QAfterFilterCondition> createdAtEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dailyDaysOfWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dailyDaysOfWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dailyDaysOfWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dailyDaysOfWeek',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'dailyDaysOfWeek',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> dailyDaysOfWeekIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'dailyDaysOfWeek',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'dailyDaysOfWeek',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'dailyDaysOfWeek',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'dailyDaysOfWeek',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      dailyDaysOfWeekLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'dailyDaysOfWeek',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> dailyTimeMinutesEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dailyTimeMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> dailyTimeMinutesGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dailyTimeMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> dailyTimeMinutesLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dailyTimeMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> dailyTimeMinutesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dailyTimeMinutes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> defaultExtrasLengthEqualTo(
      int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'defaultExtras',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> defaultExtrasIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'defaultExtras',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> defaultExtrasIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'defaultExtras',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> defaultExtrasLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'defaultExtras',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition>
      defaultExtrasLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'defaultExtras',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> defaultExtrasLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'defaultExtras',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'labelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'labelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'labelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'labelId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'labelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'labelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'labelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'labelId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'labelId',
        value: '',
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> labelIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'labelId',
        value: '',
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameContains(String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameMatches(String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> updatedAtEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<Label, Label, QAfterFilterCondition> updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension LabelQueryObject on QueryBuilder<Label, Label, QFilterCondition> {
  QueryBuilder<Label, Label, QAfterFilterCondition> defaultExtrasElement(
      FilterQuery<OrderExtra> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'defaultExtras');
    });
  }
}

extension LabelQueryLinks on QueryBuilder<Label, Label, QFilterCondition> {}

extension LabelQuerySortBy on QueryBuilder<Label, Label, QSortBy> {
  QueryBuilder<Label, Label, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByDailyTimeMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dailyTimeMinutes', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByDailyTimeMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dailyTimeMinutes', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByLabelId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labelId', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByLabelIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labelId', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension LabelQuerySortThenBy on QueryBuilder<Label, Label, QSortThenBy> {
  QueryBuilder<Label, Label, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByDailyTimeMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dailyTimeMinutes', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByDailyTimeMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dailyTimeMinutes', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByLabelId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labelId', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByLabelIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labelId', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<Label, Label, QAfterSortBy> thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension LabelQueryWhereDistinct on QueryBuilder<Label, Label, QDistinct> {
  QueryBuilder<Label, Label, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<Label, Label, QDistinct> distinctByDailyDaysOfWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dailyDaysOfWeek');
    });
  }

  QueryBuilder<Label, Label, QDistinct> distinctByDailyTimeMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dailyTimeMinutes');
    });
  }

  QueryBuilder<Label, Label, QDistinct> distinctByLabelId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'labelId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Label, Label, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Label, Label, QDistinct> distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension LabelQueryProperty on QueryBuilder<Label, Label, QQueryProperty> {
  QueryBuilder<Label, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Label, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<Label, List<int>, QQueryOperations> dailyDaysOfWeekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dailyDaysOfWeek');
    });
  }

  QueryBuilder<Label, int, QQueryOperations> dailyTimeMinutesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dailyTimeMinutes');
    });
  }

  QueryBuilder<Label, List<OrderExtra>, QQueryOperations>
      defaultExtrasProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'defaultExtras');
    });
  }

  QueryBuilder<Label, String, QQueryOperations> labelIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'labelId');
    });
  }

  QueryBuilder<Label, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<Label, DateTime, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Label _$LabelFromJson(Map<String, dynamic> json) => Label(
      labelId: json['labelId'] as String,
      name: json['name'] as String,
      dailyDaysOfWeek: (json['daily_days_of_week'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [1, 2, 3, 4, 5, 6, 7],
      dailyTimeMinutes: (json['daily_time_minutes'] as num?)?.toInt() ?? 660,
      defaultExtras: (json['default_extras'] as List<dynamic>?)
              ?.map((e) => OrderExtra.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    )..id = (json['id'] as num).toInt();

Map<String, dynamic> _$LabelToJson(Label instance) => <String, dynamic>{
      'id': instance.id,
      'labelId': instance.labelId,
      'name': instance.name,
      'daily_days_of_week': instance.dailyDaysOfWeek,
      'daily_time_minutes': instance.dailyTimeMinutes,
      'default_extras': instance.defaultExtras,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

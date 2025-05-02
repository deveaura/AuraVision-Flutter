import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/presentation/cubit/base/base_cubit_state.dart';

part 'records_state.dart';

class RecordsCubit extends Cubit<RecordsState> {
  RecordsCubit() : super(RecordsInitial());
}

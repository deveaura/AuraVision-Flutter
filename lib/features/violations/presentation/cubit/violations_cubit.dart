import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/cubit/base/base_cubit_state.dart';

part 'violations_state.dart';

class ViolationsCubit extends Cubit<ViolationsState> {
  ViolationsCubit() : super(ViolationsInitial());
}

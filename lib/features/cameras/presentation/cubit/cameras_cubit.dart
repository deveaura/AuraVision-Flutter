import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/cubit/base/base_cubit_state.dart';

part 'cameras_state.dart';

class CamerasCubit extends Cubit<CamerasState> {
  CamerasCubit() : super(CamerasInitial());
}

part of 'all_faculties_cubit.dart';

@immutable
abstract class AllFacultiesState {
  const AllFacultiesState();
}

 class AllFacultiesInitial extends AllFacultiesState {}

 class AllFacultiesStateLoading extends AllFacultiesState {}

 class AllFacultiesStateSuccess extends AllFacultiesState {
   final List<AllFacultiesModel> faculties;
   const AllFacultiesStateSuccess(this.faculties);
 }

 class AllFacultiesStateFailure extends AllFacultiesState {
   final String errorMessage;
   const AllFacultiesStateFailure(this.errorMessage);
 }
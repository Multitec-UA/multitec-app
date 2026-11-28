/// Who the signed-in person is for Multitec.
enum MemberRole {
  visitor,
  socio,
  junta;

  bool get isMember => this != MemberRole.visitor;
  bool get isBoard => this == MemberRole.junta;
}

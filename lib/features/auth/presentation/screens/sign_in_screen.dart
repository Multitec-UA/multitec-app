import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/failure_localization.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:multitec_app/features/auth/presentation/cubits/sign_in_cubit.dart';
import 'package:multitec_app/features/auth/presentation/widgets/privacy_policy_text.dart';
import 'package:multitec_app/features/auth/presentation/widgets/sign_in_form.dart';

/// The Android and iOS apps' front door (the web build is signed in by IAP
/// and never shows it). One way in: Google, with the @multitecua.com account.
/// The server checks the domain again on every call; this screen only says
/// it clearly and explains a refused account in place.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.mtColors.ink,
      body: BlocProvider(
        create: (_) => SignInCubit(locator<SignInWithGoogleUseCase>()),
        child: const SafeArea(child: _Body()),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final s = context.mtSpacing;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: s.s5, vertical: s.s6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Mark(),
              SizedBox(height: s.s6),
              const _Intro(),
              SizedBox(height: s.s5),
              const _DomainNotice(),
              SizedBox(height: s.s6),
              const SignInForm(),
              const _ErrorPanel(),
              SizedBox(height: s.s5),
              const PrivacyPolicyText(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The logo inside the association's hexagon, as on the other v2 screens.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Center(
      child: Container(
        width: 120,
        height: 110,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: c.inkRaised,
          shape: MtHexagon(side: BorderSide(color: c.accent, width: 3)),
        ),
        child: Image.asset(
          'assets/pngs/multitec_logo.png',
          width: 64,
          height: 64,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final l10n = context.l10n;
    return Column(
      children: [
        Text(
          l10n.signInEyebrow.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MtFontSize.sm,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: c.accent,
          ),
        ),
        SizedBox(height: context.mtSpacing.s2),
        Semantics(
          header: true,
          child: Text(
            l10n.signInWelcomeTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: MtFontSize.xl,
              fontWeight: FontWeight.w700,
              height: 1.15,
              color: c.text,
            ),
          ),
        ),
        SizedBox(height: context.mtSpacing.s3),
        Text(
          l10n.signInWelcomeDescription,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MtFontSize.base,
            height: 1.45,
            color: c.textDim,
          ),
        ),
      ],
    );
  }
}

class _DomainNotice extends StatelessWidget {
  const _DomainNotice();

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    final s = context.mtSpacing;
    return Container(
      padding: EdgeInsets.all(s.s4),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: BorderRadius.circular(context.mtShape.rLg),
        border: Border(left: BorderSide(color: c.accent, width: 3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, size: 20, color: c.accent),
          SizedBox(width: s.s3),
          Expanded(
            child: Text(
              context.l10n.domainRestrictionNotice,
              style: TextStyle(
                fontSize: MtFontSize.sm,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A refused sign-in is explained where the member is looking, and stays
/// until the next try. A closed Google sheet is not an error.
class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel();

  @override
  Widget build(BuildContext context) {
    final failure = context.select<SignInCubit, Failure?>(
      (cubit) => cubit.state.status.isFailure ? cubit.state.failure : null,
    );
    if (failure == null || failure.code == 'sign_in_cancelled') {
      return const SizedBox.shrink();
    }
    final c = context.mtColors;
    final s = context.mtSpacing;
    return Padding(
      padding: EdgeInsets.only(top: s.s4),
      child: Semantics(
        liveRegion: true,
        child: Container(
          key: const Key('sign-in-error'),
          padding: EdgeInsets.all(s.s4),
          decoration: BoxDecoration(
            color: c.inkRaised,
            borderRadius: BorderRadius.circular(context.mtShape.rLg),
            border: Border.all(color: c.warnText),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, size: 20, color: c.warnText),
              SizedBox(width: s.s3),
              Expanded(
                child: Text(
                  failure.toSignInFailureMessage(context),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    height: 1.4,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension SignInFailureL10nX on Failure {
  String toSignInFailureMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      NetworkFailure _ => l10n.signInNetworkError,
      TimeoutFailure _ => l10n.signInTimeoutError,
      AppFailure(code: 'domain-not-allowed') => l10n.signInDomainError,
      _ => toLocalizedMessage(context),
    };
  }
}

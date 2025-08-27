import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import '../../../../core/constants/auth_colors.dart';
import '../../../../core/constants/auth_text_styles.dart';
import '../../../../core/constants/auth_constants.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'login_page.dart';
import 'otp_verification_page.dart';

/// Registration page allowing new users to create an account
/// Follows the UI design provided in the mockup with enhanced phone input
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _isPasswordVisible = false;

  // Enhanced phone handling
  String _completePhoneNumber = '';
  PhoneNumber? _currentPhoneNumber;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            // Extract the raw error message from the backend response
            String errorMessage = state.message;

            print("DEBUG: Raw error message: '$errorMessage'");

            // Check if the error contains the specific format we're looking for
            if (errorMessage.contains("email") &&
                errorMessage.contains("exists")) {
              errorMessage = "Account with this email address already exists.";
            } else if (errorMessage.contains("ServerException")) {
              // Parse the error message to extract the relevant part
              try {
                // Direct approach to manually extract error from logs
                final errorData =
                    RegExp(r'"email":\["(.*?)"\]').firstMatch(errorMessage);
                if (errorData != null && errorData.groupCount >= 1) {
                  errorMessage = errorData.group(1) ?? errorMessage;
                } else {
                  // Try to extract from server response logs
                  final errorLogs =
                      RegExp(r'Response Text:[\s\S]*?{"email":\["(.*?)"\]}')
                          .firstMatch(errorMessage);
                  if (errorLogs != null && errorLogs.groupCount >= 1) {
                    errorMessage = errorLogs.group(1) ?? errorMessage;
                  }
                }
              } catch (e) {
                print("DEBUG: Error parsing error message: $e");
              }
            }

            print("DEBUG: Extracted error message: '$errorMessage'");

            // Show error message with enhanced styling
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: AuthColors.authErrorColor,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                action: SnackBarAction(
                  label: 'OK',
                  textColor: Colors.white,
                  onPressed: () =>
                      ScaffoldMessenger.of(context).hideCurrentSnackBar(),
                ),
              ),
            );
          } else if (state is AuthOtpRequired) {
            // Keep existing OTP navigation code
            context.push(
                '/otp-verification?accId=${state.accId}&purpose=${Uri.encodeComponent(state.purpose)}&message=${Uri.encodeComponent(state.message)}');
          }
        },
        child: Container(
          decoration: const BoxDecoration(
            gradient: AuthColors.authPrimaryGradient,
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Top section with back button and title
                _buildTopSection(),

                // Expanded white container with form
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AuthColors.authBackgroundWhite,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: _buildFormSection(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build the top section with back button and title
  Widget _buildTopSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(
              Icons.arrow_back,
              color: AuthColors.authTextOnPrimary,
              size: 24,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),

          const SizedBox(height: 32),

          // Title and subtitle
          Text(
            'Sign Up',
            style: AuthTextStyles.authPageTitle,
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Text(
                'Already have an account? ',
                style: AuthTextStyles.authPageSubtitle.copyWith(
                  color: AuthColors.authTextOnPrimary.withOpacity(0.8),
                ),
              ),
              TextButton(
                onPressed: _navigateToLogin,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Log In',
                  style: AuthTextStyles.authLinkPrimary.copyWith(
                    color: AuthColors.authTextOnPrimary,
                    decoration: TextDecoration.underline,
                    decorationColor: AuthColors.authTextOnPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build the form section with inputs and buttons
  Widget _buildFormSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),

            // Full name field
            CustomTextField(
              hintText: 'Enter your full name',
              controller: _nameController,
              focusNode: _nameFocusNode,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              onSubmitted: (_) => _emailFocusNode.requestFocus(),
              validator: _validateName,
            ),

            const SizedBox(height: 16),

            // Email field
            CustomTextField(
              hintText: 'Enter your email address',
              controller: _emailController,
              focusNode: _emailFocusNode,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _phoneFocusNode.requestFocus(),
              validator: _validateEmail,
            ),

            const SizedBox(height: 16),

            // Enhanced Phone field with IntlPhoneField
            _buildPhoneField(),

            const SizedBox(height: 16),

            // Password field with manual TextFormField to ensure proper obscureText handling
            TextFormField(
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              obscureText: !_isPasswordVisible,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _handleSignUp(),
              validator: _validatePassword,
              style: const TextStyle(
                color: AuthColors.authTextPrimary,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                hintText: 'Password',
                hintStyle: TextStyle(
                  color: AuthColors.authTextSecondary.withOpacity(0.6),
                  fontSize: 16,
                ),
                filled: true,
                fillColor: AuthColors.authBackgroundGray,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                      AuthConstants.authInputBorderRadius),
                  borderSide: const BorderSide(
                    color: AuthColors.authBorderLight,
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                      AuthConstants.authInputBorderRadius),
                  borderSide: const BorderSide(
                    color: AuthColors.authBorderLight,
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                      AuthConstants.authInputBorderRadius),
                  borderSide: const BorderSide(
                    color: AuthColors.authBorderFocus,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                      AuthConstants.authInputBorderRadius),
                  borderSide: const BorderSide(
                    color: AuthColors.authBorderError,
                    width: 1,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                      AuthConstants.authInputBorderRadius),
                  borderSide: const BorderSide(
                    color: AuthColors.authBorderError,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AuthConstants.authInputPaddingVertical,
                  horizontal: AuthConstants.authInputPaddingHorizontal,
                ),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AuthColors.authIconSecondary,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Password requirements helper text
            Text(
              'Password must contain at least 8 characters with uppercase, lowercase, and number',
              style: AuthTextStyles.authHelperText.copyWith(
                color: AuthColors.authTextSecondary,
              ),
            ),

            const SizedBox(height: 32),

            // Sign up button
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                return CustomButton.primary(
                  text: 'Sign Up',
                  onPressed: _handleSignUp,
                  isLoading: state is AuthLoading,
                );
              },
            ),

            const SizedBox(height: 24),

            // Or divider
            _buildOrDivider(),

            const SizedBox(height: 24),

            // Google sign-up button
            CustomButton.google(
              text: AuthConstants.googleSignUpButtonText,
              onPressed: _handleGoogleSignUp,
              isLoading: false, // TODO: Implement Google sign-up loading state
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  /// Build enhanced phone field with country code support
  Widget _buildPhoneField() {
    return SizedBox(
      height: 64, // Slightly taller to accommodate validation messages
      child: IntlPhoneField(
        controller: _phoneController,
        focusNode: _phoneFocusNode,
        validator: _validatePhoneNumber,
        disableLengthCheck: true, // Use custom validation instead
        decoration: InputDecoration(
          hintText: '795361135', // Valid 9-digit Kenya format example
          hintStyle: TextStyle(
            color: AuthColors.authTextSecondary.withOpacity(0.6),
            fontSize: 16,
          ),
          filled: true,
          fillColor: AuthColors.authBackgroundGray,
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AuthConstants.authInputBorderRadius),
            borderSide: const BorderSide(
              color: AuthColors.authBorderLight,
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AuthConstants.authInputBorderRadius),
            borderSide: const BorderSide(
              color: AuthColors.authBorderLight,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AuthConstants.authInputBorderRadius),
            borderSide: const BorderSide(
              color: AuthColors.authBorderFocus,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AuthConstants.authInputBorderRadius),
            borderSide: const BorderSide(
              color: AuthColors.authBorderError,
              width: 1,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AuthConstants.authInputBorderRadius),
            borderSide: const BorderSide(
              color: AuthColors.authBorderError,
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: AuthConstants.authInputPaddingVertical,
            horizontal: AuthConstants.authInputPaddingHorizontal,
          ),
        ),
        style: const TextStyle(
          color: AuthColors.authTextPrimary,
          fontSize: 16,
        ),
        initialCountryCode: 'KE', // Default to Kenya
        dropdownTextStyle: const TextStyle(
          color: AuthColors.authTextPrimary,
          fontSize: 16,
        ),
        flagsButtonPadding: const EdgeInsets.symmetric(horizontal: 8),
        textInputAction: TextInputAction.next,
        onSubmitted: (_) {
          _passwordFocusNode.requestFocus();
        },
        onChanged: (phone) {
          // Store the complete phone number with country code
          _completePhoneNumber = phone.completeNumber;
          _currentPhoneNumber = phone;
        },
      ),
    );
  }

  /// Enhanced phone number validation with comprehensive country support
  String? _validatePhoneNumber(PhoneNumber? phoneNumber) {
    if (phoneNumber == null) {
      return 'Please enter your phone number';
    }

    if (phoneNumber.number.isEmpty) {
      return 'Please enter your phone number';
    }

    // Get the country code and number
    String countryCode = phoneNumber.countryCode;
    String number = phoneNumber.number;
    String completeNumber = phoneNumber.completeNumber;

    // Store the complete phone number for later use
    _completePhoneNumber = completeNumber;
    _currentPhoneNumber = phoneNumber;

    // Custom validation for different countries
    switch (countryCode) {
      case '254': // Kenya
        // Kenya mobile numbers: 7XXXXXXXX or 1XXXXXXXX (9 digits)
        // or 07XXXXXXXX, 01XXXXXXXX (10 digits with leading 0)
        if (number.length == 9) {
          // Valid 9-digit format (7XXXXXXXX, 1XXXXXXXX)
          if (number.startsWith('7') || number.startsWith('1')) {
            return null; // Valid
          }
        } else if (number.length == 10) {
          // Valid 10-digit format with leading 0
          if (number.startsWith('07') || number.startsWith('01')) {
            return null; // Valid
          }
        }
        return 'Please enter a valid Kenyan phone number';

      case '256': // Uganda
        if (number.length == 9 && number.startsWith('7')) {
          return null; // Valid
        }
        return 'Please enter a valid Ugandan phone number';

      case '255': // Tanzania
        if (number.length == 9 &&
            (number.startsWith('6') || number.startsWith('7'))) {
          return null; // Valid
        }
        return 'Please enter a valid Tanzanian phone number';

      case '1': // US/Canada
        if (number.length == 10) {
          return null; // Valid
        }
        return 'Please enter a valid phone number';

      case '44': // UK
        if (number.length >= 10 && number.length <= 11) {
          return null; // Valid
        }
        return 'Please enter a valid UK phone number';

      default:
        // For other countries, use basic length validation
        if (number.length >= 7 && number.length <= 15) {
          return null; // Valid
        }
        return 'Please enter a valid phone number';
    }
  }

  /// Build the "Or" divider between email and Google signup
  Widget _buildOrDivider() {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: AuthColors.authBorderLight,
            thickness: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Or',
            style: AuthTextStyles.authDividerText.copyWith(
              color: AuthColors.authTextSecondary,
            ),
          ),
        ),
        const Expanded(
          child: Divider(
            color: AuthColors.authBorderLight,
            thickness: 1,
          ),
        ),
      ],
    );
  }

  /// Validate full name input
  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }

    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }

    if (value.trim().length > AuthConstants.authMaxNameLength) {
      return 'Name must be less than ${AuthConstants.authMaxNameLength} characters';
    }

    // Use auth constants name pattern for validation
    if (!RegExp(AuthConstants.authNamePattern).hasMatch(value.trim())) {
      return 'Please enter a valid name (letters and spaces only)';
    }

    return null;
  }

  /// Validate email input
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }

    if (value.trim().length > AuthConstants.authMaxEmailLength) {
      return 'Email must be less than ${AuthConstants.authMaxEmailLength} characters';
    }

    // Use auth constants email pattern for validation
    if (!RegExp(AuthConstants.authEmailPattern).hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Validate password input
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }

    if (value.length < AuthConstants.authMinPasswordLength) {
      return 'Password must be at least ${AuthConstants.authMinPasswordLength} characters';
    }

    if (value.length > AuthConstants.authMaxPasswordLength) {
      return 'Password must be less than ${AuthConstants.authMaxPasswordLength} characters';
    }

    // Use auth constants password pattern for validation
    if (!RegExp(AuthConstants.authPasswordPattern).hasMatch(value)) {
      return 'Password must contain uppercase, lowercase, and number';
    }

    return null;
  }

  /// Handle sign up button press
  void _handleSignUp() {
    if (_formKey.currentState?.validate() ?? false) {
      // Use the complete phone number with country code if available
      String finalPhoneNumber = _completePhoneNumber.isNotEmpty
          ? _completePhoneNumber
          : _formatPhoneNumber(_phoneController.text.trim());

      // Dispatch registration event to AuthBloc
      context.read<AuthBloc>().add(
            AuthRegisterRequested(
              email: _emailController.text.trim(),
              phone: finalPhoneNumber,
              password: _passwordController.text,
              fullName: _nameController.text.trim(),
            ),
          );
    }
  }

  /// Format phone number to ensure consistency with API expectations (fallback)
  String _formatPhoneNumber(String phone) {
    // Remove all spaces and formatting
    String cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');

    // Ensure phone number starts with country code
    if (cleanPhone.startsWith('0')) {
      // Replace leading 0 with +254 for Kenyan numbers
      cleanPhone = '+254${cleanPhone.substring(1)}';
    } else if (cleanPhone.startsWith('254') && !cleanPhone.startsWith('+254')) {
      // Add + prefix if missing
      cleanPhone = '+$cleanPhone';
    } else if (!cleanPhone.startsWith('+')) {
      // For other formats, assume Kenyan number and add +254
      cleanPhone = '+254$cleanPhone';
    }

    return cleanPhone;
  }

  /// Handle Google sign-up
  void _handleGoogleSignUp() {
    // TODO: Implement Google sign-up
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Google sign-up not implemented yet'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Navigate to login page
  void _navigateToLogin() {
    context.go('/login');
  }
}

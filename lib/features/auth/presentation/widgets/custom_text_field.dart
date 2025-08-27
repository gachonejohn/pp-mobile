import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

/// Custom text field widget following the design system
/// Provides consistent styling and validation across the app
class CustomTextField extends StatefulWidget {
  final String? label;
  final String? hintText;
  final String? errorText;
  final String? helperText;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final EdgeInsetsGeometry? contentPadding;
  final bool autofocus;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;

  const CustomTextField({
    super.key,
    this.label,
    this.hintText,
    this.errorText,
    this.helperText,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.validator,
    this.inputFormatters,
    this.contentPadding,
    this.autofocus = false,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
  });

  /// Email input field constructor
  const CustomTextField.email({
    super.key,
    this.label = 'Email',
    this.hintText = 'Enter your email',
    this.errorText,
    this.helperText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autofocus = false,
    this.focusNode,
    this.enabled = true,
  })  : keyboardType = TextInputType.emailAddress,
        textInputAction = TextInputAction.next,
        obscureText = false,
        readOnly = false,
        maxLines = 1,
        minLines = null,
        maxLength = null,
        prefixIcon = const Icon(Icons.email_outlined),
        suffixIcon = null,
        onTap = null,
        onEditingComplete = null,
        inputFormatters = null,
        contentPadding = null,
        textCapitalization = TextCapitalization.none;

  /// Password input field constructor
  const CustomTextField.password({
    super.key,
    this.label = 'Password',
    this.hintText = 'Enter your password',
    this.errorText,
    this.helperText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autofocus = false,
    this.focusNode,
    this.enabled = true,
    Widget? suffixIcon,
  })  : keyboardType = TextInputType.visiblePassword,
        textInputAction = TextInputAction.done,
        obscureText = true,
        readOnly = false,
        maxLines = 1,
        minLines = null,
        maxLength = null,
        prefixIcon = const Icon(Icons.lock_outline),
        suffixIcon = suffixIcon,
        onTap = null,
        onEditingComplete = null,
        inputFormatters = null,
        contentPadding = null,
        textCapitalization = TextCapitalization.none;

  /// Phone number input field constructor
  const CustomTextField.phone({
    super.key,
    this.label = 'Phone Number',
    this.hintText = 'Enter your phone number',
    this.errorText,
    this.helperText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autofocus = false,
    this.focusNode,
    this.enabled = true,
  })  : keyboardType = TextInputType.phone,
        textInputAction = TextInputAction.next,
        obscureText = false,
        readOnly = false,
        maxLines = 1,
        minLines = null,
        maxLength = 17,
        prefixIcon = const Icon(Icons.phone_outlined),
        suffixIcon = null,
        onTap = null,
        onEditingComplete = null,
        inputFormatters = null,
        contentPadding = null,
        textCapitalization = TextCapitalization.none;

  /// Name input field constructor
  const CustomTextField.name({
    super.key,
    this.label = 'Full Name',
    this.hintText = 'Enter your full name',
    this.errorText,
    this.helperText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autofocus = false,
    this.focusNode,
    this.enabled = true,
  })  : keyboardType = TextInputType.name,
        textInputAction = TextInputAction.next,
        obscureText = false,
        readOnly = false,
        maxLines = 1,
        minLines = null,
        maxLength = 255,
        prefixIcon = const Icon(Icons.person_outline),
        suffixIcon = null,
        onTap = null,
        onEditingComplete = null,
        inputFormatters = null,
        contentPadding = null,
        textCapitalization = TextCapitalization.words;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
    _focusNode = widget.focusNode ?? FocusNode();

    // Listen to focus changes
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Standardize the height for all fields.
    const fieldHeight = 48.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTextStyles.label,
          ),
          const SizedBox(height: 8),
        ],
        // Use SizedBox to ensure all fields have the same height
        SizedBox(
          height: fieldHeight,
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            obscureText: _obscureText,
            readOnly: widget.readOnly,
            enabled: widget.enabled,
            maxLines: 1,
            minLines: 1,
            maxLength: widget.maxLength,
            autofocus: widget.autofocus,
            textCapitalization: widget.textCapitalization,
            onTap: widget.onTap,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            onEditingComplete: widget.onEditingComplete,
            validator: widget.validator,
            inputFormatters: widget.inputFormatters,
            style: AppTextStyles.inputText,
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: AppTextStyles.inputHint,
              errorText: widget.errorText,
              errorStyle: AppTextStyles.inputError,
              helperText: widget.helperText,
              helperStyle: AppTextStyles.caption,
              prefixIcon: widget.prefixIcon != null
                  ? _buildIconWrapper(widget.prefixIcon!)
                  : null,
              suffixIcon: _buildSuffixIcon(),
              filled: true,
              fillColor: widget.enabled
                  ? AppColors.backgroundSecondary
                  : AppColors.backgroundSecondary.withOpacity(0.5),
              contentPadding: widget.contentPadding ??
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              border: _buildBorder(),
              enabledBorder: _buildBorder(),
              focusedBorder: _buildBorder(isFocused: true),
              errorBorder: _buildBorder(isError: true),
              focusedErrorBorder: _buildBorder(isFocused: true, isError: true),
              disabledBorder: _buildBorder(isDisabled: true),
              counterText: '', // Hide character counter
            ),
          ),
        ),
      ],
    );
  }

  /// Build suffix icon with password visibility toggle if needed
  Widget? _buildSuffixIcon() {
    // Only show the password toggle for password fields
    if (widget.keyboardType == TextInputType.visiblePassword) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.iconSecondary,
          size: 20,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    }

    if (widget.suffixIcon != null) {
      return _buildIconWrapper(widget.suffixIcon!);
    }

    return null;
  }

  /// Wrap icons with consistent styling
  Widget _buildIconWrapper(Widget icon) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: IconTheme(
        data: IconThemeData(
          color: _isFocused ? AppColors.primary500 : AppColors.iconSecondary,
          size: 20,
        ),
        child: icon,
      ),
    );
  }

  /// Build input border based on state
  InputBorder _buildBorder({
    bool isFocused = false,
    bool isError = false,
    bool isDisabled = false,
  }) {
    Color? borderColor;
    double borderWidth = 1.5;

    if (isError) {
      borderColor = AppColors.errorColor;
    } else if (isFocused || _isFocused) {
      borderColor = AppColors.borderFocus;
    } else if (isDisabled) {
      borderColor = AppColors.borderLight.withOpacity(0.5);
    } else {
      borderColor = AppColors.borderLight;
      borderWidth = 1.0;
    }

    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: borderColor ?? Colors.transparent,
        width: borderWidth,
      ),
    );
  }
}

/// Specialized OTP input field for verification codes
class OtpTextField extends StatelessWidget {
  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final TextEditingController? controller;
  final bool autofocus;
  final String? errorText;

  const OtpTextField({
    super.key,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.controller,
    this.autofocus = true,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            length,
            (index) => _buildOtpBox(context, index),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            errorText!,
            style: AppTextStyles.inputError,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildOtpBox(BuildContext context, int index) {
    return Container(
      width: 48,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        border: Border.all(
          color: errorText != null ? AppColors.errorColor : AppColors.borderLight,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextFormField(
        controller: index == 0 ? controller : null,
        autofocus: index == 0 && autofocus,
        textAlign: TextAlign.center,
        style: AppTextStyles.h4,
        keyboardType: TextInputType.number,
        maxLength: length,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: const InputDecoration(
          border: InputBorder.none,
          counterText: '',
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (value) {
          onChanged?.call(value);
          if (value.length == length) {
            onCompleted?.call(value);
          }
        },
      ),
    );
  }
}
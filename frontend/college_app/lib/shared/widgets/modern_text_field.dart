import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/colors.dart';

class ModernTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final String? hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final VoidCallback? onSuffixTap;
  final bool enabled;

  const ModernTextField({
    Key? key,
    this.controller,
    required this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onSuffixTap,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<ModernTextField> createState() => _ModernTextFieldState();
}

class _ModernTextFieldState extends State<ModernTextField> {
  bool _isFocused = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
        border: Border.all(
          color: _isFocused
              ? Color(0xFF6366F1) // Indigo
              : Colors.grey.shade300,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _isFocused
                ? Color(0xFF6366F1).withOpacity(0.15)
                : Colors.black.withOpacity(0.04),
            blurRadius: _isFocused ? 12 : 4,
            offset: Offset(0, _isFocused ? 4 : 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        validator: widget.validator,
        enabled: widget.enabled,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Colors.grey.shade900,
          letterSpacing: 0.1,
        ),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hintText,
          prefixIcon: widget.prefixIcon != null
              ? Container(
                  margin: const EdgeInsets.only(left: 14, right: 10),
                  child: Icon(
                    widget.prefixIcon!,
                    color: _isFocused
                        ? Color(0xFF6366F1)
                        : Colors.grey.shade500,
                    size: 22,
                  ),
                )
              : null,
          suffixIcon: widget.suffixIcon != null
              ? Container(
                  margin: const EdgeInsets.only(right: 14),
                  child: GestureDetector(
                    onTap: widget.onSuffixTap,
                    child: Icon(
                      widget.suffixIcon!,
                      color: _isFocused
                          ? Color(0xFF6366F1)
                          : Colors.grey.shade500,
                      size: 22,
                    ),
                  ),
                )
              : null,
          labelStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _isFocused
                ? Color(0xFF6366F1)
                : Colors.grey.shade600,
            letterSpacing: 0.1,
          ),
          hintStyle: GoogleFonts.inter(
            fontSize: 14,
            color: Colors.grey.shade400,
            letterSpacing: 0.1,
          ),
          floatingLabelStyle: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6366F1),
            letterSpacing: 0.3,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          prefixIconConstraints: const BoxConstraints(minWidth: 50),
          suffixIconConstraints: const BoxConstraints(minWidth: 50),
        ),
      ),
    );
  }
}

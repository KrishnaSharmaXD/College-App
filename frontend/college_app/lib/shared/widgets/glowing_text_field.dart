import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GlowingTextField extends StatefulWidget {
  final String label, hintText;
  final TextEditingController controller;
  final IconData? prefixIcon, suffixIcon;
  final bool obscureText;
  final VoidCallback? onSuffixTap;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  const GlowingTextField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.validator,
    this.keyboardType,
  });

  @override
  State<GlowingTextField> createState() => _GlowingTextFieldState();
}

class _GlowingTextFieldState extends State<GlowingTextField> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isFocused 
              ? Theme.of(context).colorScheme.primary 
              : Colors.grey.shade300,
          width: 2,
        ),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                )
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                )
              ],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        obscureText: widget.obscureText,
        validator: widget.validator,
        keyboardType: widget.keyboardType,
        style: GoogleFonts.manrope(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade900,
        ),
        decoration: InputDecoration(
          prefixIcon: widget.prefixIcon == null
              ? null
              : Icon(
                  widget.prefixIcon,
                  color: _isFocused 
                      ? Theme.of(context).colorScheme.primary 
                      : Colors.grey.shade500,
                  size: 22,
                ),
          suffixIcon: widget.suffixIcon == null
              ? null
              : GestureDetector(
                  onTap: widget.onSuffixTap,
                  child: Icon(
                    widget.suffixIcon,
                    color: _isFocused 
                        ? Theme.of(context).colorScheme.primary 
                        : Colors.grey.shade500,
                    size: 22,
                  ),
                ),
          labelText: widget.label,
          hintText: widget.hintText,
          hintStyle: GoogleFonts.manrope(
            color: Colors.grey.shade400,
            fontWeight: FontWeight.w400,
            fontSize: 14,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          labelStyle: GoogleFonts.manrope(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: _isFocused 
                ? Theme.of(context).colorScheme.primary 
                : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
}

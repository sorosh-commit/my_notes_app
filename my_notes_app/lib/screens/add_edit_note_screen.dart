import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../models/note.dart';
import '../repositories/note_repository.dart';
import '../services/image_service.dart';
import '../services/location_service.dart';
import '../utils/validators.dart';
import '../utils/feedback.dart';
import '../widgets/note_image.dart';

class AddEditNoteScreen extends StatefulWidget {
  const AddEditNoteScreen({
    super.key,
    required this.repository,
    required this.images,
    required this.location,
    this.note,
    this.recoveredImage,
  });
  final NoteRepository repository;
  final ImageService images;
  final LocationService location;
  final Note? note;
  final String? recoveredImage;
  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title, _body;
  String? _image;
  double? _lat, _lng;
  bool _busy = false, _changed = false, _saved = false, _allowPop = false;
  final Set<String> _drafts = {};
  @override
  void initState() {
    super.initState();
    final note = widget.note;
    _title = TextEditingController(text: note?.title ?? '');
    _body = TextEditingController(text: note?.body ?? '');
    _image = widget.recoveredImage ?? note?.imagePath;
    _lat = note?.lat;
    _lng = note?.lng;
    if (widget.recoveredImage != null) {
      _drafts.add(widget.recoveredImage!);
      _changed = true;
    }
    _title.addListener(_dirty);
    _body.addListener(_dirty);
  }

  void _dirty() {
    if (!_changed && mounted) setState(() => _changed = true);
  }

  Future<void> _cleanup(String path) async {
    try {
      await widget.images.remove(path);
    } catch (_) {
      /* Startup prune retries failed cleanup. */
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    for (final path in _drafts) {
      if (!_saved || path != _image) unawaited(_cleanup(path));
    }
    super.dispose();
  }

  Future<void> _back() async {
    if (_busy) return;
    final discard =
        !_changed ||
        await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Unsaved changes'),
                content: const Text(
                  'Leave this page? Your changes will be discarded.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Keep editing'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Leave'),
                  ),
                ],
              ),
            ) ==
            true;
    if (discard && mounted) {
      setState(() => _allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  Future<void> _pick(ImageSource source) async {
    setState(() => _busy = true);
    try {
      final path = await widget.images.pick(source);
      if (path != null) {
        if (!mounted) {
          await _cleanup(path);
          return;
        }
        final old = _image;
        _drafts.add(path);
        setState(() {
          _image = path;
          _changed = true;
        });
        if (old != null && _drafts.contains(old)) {
          await _cleanup(old);
          _drafts.remove(old);
        }
      }
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Could not access the photo. Check camera permission and free storage.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _position() async {
    setState(() => _busy = true);
    try {
      final position = await widget.location.current();
      if (mounted) {
        setState(() {
          _lat = position.latitude;
          _lng = position.longitude;
          _changed = true;
        });
      }
    } on LocationFailure catch (e) {
      if (!mounted) return;
      if (e.settings || e.gps) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            action: SnackBarAction(
              label: 'Settings',
              onPressed: () async {
                try {
                  await widget.location.settings(gps: e.gps);
                } catch (_) {
                  if (mounted) {
                    showMessage(context, 'Could not open device settings.');
                  }
                }
              },
            ),
          ),
        );
      } else {
        showMessage(context, e.message);
      }
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Could not get your location. Try again or save without a location.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await widget.repository.save(
        Note(
          id: widget.note?.id,
          title: _title.text,
          body: _body.text,
          imagePath: _image,
          lat: _lat,
          lng: _lng,
        ),
      );
      _saved = true;
      final old = widget.note?.imagePath;
      if (old != null && old != _image) await _cleanup(old);
      if (mounted) {
        setState(() {
          _busy = false;
          _allowPop = true;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.pop(context);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(
          context,
          'Could not save the note. Check free storage and try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) _back();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'New note' : 'Edit note'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _busy ? null : _back,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Form(
              key: _form,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _title,
                      enabled: !_busy,
                      validator: validateTitle,
                      maxLength: 160,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Note title',
                        hintText: 'What do you want to remember?',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _body,
                      enabled: !_busy,
                      minLines: 5,
                      maxLines: null,
                      decoration: const InputDecoration(
                        labelText: 'Note text',
                        alignLabelWithHint: true,
                        hintText: 'Write here…',
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text('Photo', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    if (_image != null) ...[
                      NoteImage(path: _image!, height: 240),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          onPressed: _busy
                              ? null
                              : () {
                                  final old = _image;
                                  setState(() {
                                    _image = null;
                                    _changed = true;
                                  });
                                  if (old != null && _drafts.contains(old)) {
                                    unawaited(_cleanup(old));
                                    _drafts.remove(old);
                                  }
                                },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Remove photo'),
                        ),
                      ),
                    ],
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _pick(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Choose from gallery'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _pick(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Camera'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Location',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    if (_lat != null && _lng != null) ...[
                      SelectableText(
                        'Latitude: ${_lat!.toStringAsFixed(6)}\nLongitude: ${_lng!.toStringAsFixed(6)}',
                        textDirection: TextDirection.ltr,
                      ),
                      const SizedBox(height: 8),
                    ],
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _position,
                          icon: const Icon(Icons.my_location),
                          label: Text(
                            _lat == null
                                ? 'Get current location'
                                : 'Update location',
                          ),
                        ),
                        if (_lat != null)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _lat = null;
                                    _lng = null;
                                    _changed = true;
                                  }),
                            child: const Text('Remove location'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Photo and location are optional. Saving a note does not need internet.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 32),
                    FilledButton.icon(
                      onPressed: _busy ? null : _save,
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(_busy ? 'Working…' : 'Save note'),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
# Sheet

المحتوى اللي بيطلع من تحت على compact (فلاتر، اختيار قصير، طلب إذن) كـ component مشترك (refactor 000، قرار X16، 2026-11-29). على iOS popup من تحت، وعلى Android bottom sheet، وعلى الويب والديسكتوب حوار أو menu حسب `adaptive.md`.

- من medium وأكبر نفس المحتوى بيتحول `Popover` أو `WideDialog` حسب نوعه (`adaptive.md` § الأحجام).
- `surface-raised` وزوايا `radius-xl` فوق، ومقبض ظاهر، وتقفل بالسحب أو Esc أو لمسة برا.
- الفوكس بيتحبس جواها وبيرجع للزرار اللي فتحها.
- أي حاجة جواها بتحترم الـ padding السفلي والـ safe area.
- الشكل التفصيلي والـ properties بتتأكد من Figma.

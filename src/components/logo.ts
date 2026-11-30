/**
 * The site's logo, drawn once for every place it appears: the header and the
 * docs layout (Logo.astro) and the social cards (src/pages/og/_card.ts).
 * Scorsync's own mark (from scorsync-online/public/brand/scorsync-mark.svg),
 * single-colour strokes; each place colours it with its own text colour.
 */
export const logo = {
  /** The drawing's viewBox; callers size it by height and keep the ratio. */
  viewBox: "90 170 844 680",
  width: 844,
  height: 680,
  linecap: "round",
  strokes: [
    {
      width: 36,
      paths: [
        "M 122 584 L 122 379 A 92 92 0 0 1 214 287 L 912 287",
        "M 758 201 L 912 287 L 758 373",
        "M 902 440 L 902 645 A 92 92 0 0 1 810 737 L 112 737",
        "M 266 823 L 112 737 L 266 651",
      ],
    },
    { width: 28, paths: ["M 455 512 L 569 512", "M 512 454 L 512 570"] },
  ],
};

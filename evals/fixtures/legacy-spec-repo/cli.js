const notes = [
  { title: "Buy rice", tags: ["shopping"] },
  { title: "Call the dentist", tags: ["errands"] },
];

const tag = process.argv[2];
for (const note of notes) {
  if (!tag || note.tags.includes(tag)) {
    console.log(note.title);
  }
}

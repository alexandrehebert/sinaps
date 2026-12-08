# Snow Court frost rings

[Full-map concept](generated.png) · [Native Snow Court reference](reference.png) · [ImageGen prompt](prompt.txt)

Both floor mouths use the same four-facet ice rim and a dark circular center.
A thin cyan or amber crescent identifies each endpoint. The round opening
looks the same from all four approaches. The tall ovals and the ice exit
remain visible for comparison.

For a runtime bake, use one shared rim sprite and one masked center with a
per-endpoint tint. Center both layers on the existing floor vortex anchors.
Keep the rim flush with the floor and use the current traversal timing to
animate the center brightness during intake and emergence.

The native reference has a 62 px gameplay cell. Use the chestnut (about
62 px wide) and the main ice exit silhouette (about 186 px wide) as scale
checks. The rings in the concept are a little wider than one cell. Target
a 62 px outer diameter when cutting the runtime layers and use the live
anchors for placement. The generated image is a visual study and the
runtime map has yet to be updated for this design.

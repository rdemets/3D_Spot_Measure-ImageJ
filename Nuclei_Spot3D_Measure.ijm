/*
Plugin to install : 
MorpholibJ
CLIJ2 for label expansion
3D image suite for measurement


This macro aims to measure size and volume of the spots in nuclei using Cellpose
All function used are available from the stable version of Fiji and CLIJ2, MorpholibJ, 3D image suite
Works with NVIDIA 3090 GPU, need to be tested on other GPU



Macro author R. De Mets
Version : 0.1.0 , 09/05/2025

*/

Dialog.create("GUI");
Dialog.addDirectory("Source image path","");
Dialog.show();
run("Clear Results");
run("Close All");
dirS = Dialog.getString;
filenames = getFileList(dirS);

// Open each file
for (i = 0; i < filenames.length; i++) {
//for (i = 0; i < 1; i++) {
// Open file if CZI
	currFile = dirS+filenames[i];
	if(endsWith(currFile, ".czi")) { // process czi files matching regex
		//open(currFile);
		

		run("Bio-Formats Windowless Importer", "open=[" + currFile+"]");
		title = getTitle();
		
		run("Duplicate...", "duplicate");
		rename("raw");
		
		run("Split Channels");
		selectImage("C2-raw");
		run("Duplicate...", "duplicate");
		rename("blurred");
		run("Median...", "radius=2 stack");
		
		//setAutoThreshold("Intermodes dark stack no-reset");
		//run("Convert to Mask", "method=Intermodes background=Dark create");
		
		setAutoThreshold("MaxEntropy dark stack no-reset");
		run("Convert to Mask", "method=MaxEntropy background=Dark create");
		
		//setAutoThreshold("RenyiEntropy dark stack no-reset");
		//run("Convert to Mask", "method=RenyiEntropy background=Dark create");
		
		//setAutoThreshold("Yen dark stack no-reset");
		//run("Convert to Mask", "method=Yen background=Dark create");
		
		
		run("Connected Components Labeling", "connectivity=26 type=[16 bits]");
		run("Keep Largest Region");
		rename("Labels");
		
		run("CLIJ2 Macro Extensions", "cl_device=[NVIDIA GeForce RTX 3090]");
		// dilate labels
		image1 = "Labels";
		Ext.CLIJ2_push(image1);
		image2 = "dilate_labels";
		radius = 5.0;
		Ext.CLIJ2_dilateLabels(image1, image2, radius);
		Ext.CLIJ2_pull(image2);
		
		imageCalculator("Subtract create stack", "dilate_labels","Labels");
		rename("around");
		
		run("3D Intensity Measure", "objects=Labels signal=C1-raw");
		run("3D Intensity Measure", "objects=around signal=C1-raw");
		
		
		run("3D Intensity Measure", "objects=Labels signal=C3-raw");
		run("3D Intensity Measure", "objects=around signal=C3-raw");
		
		selectWindow("Labels");

		saveAs("Tiff", currFile+"-labels.tif");
		selectWindow("around");
		saveAs("Tiff", currFile+"-around-labels.tif");
		run("Close All");
	}
}



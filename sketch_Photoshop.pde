int saveCounter = 1;
PImage original;
PImage working;
FilterManager fm;

ArrayList<PImage> history = new ArrayList<PImage>();

boolean imageLoaded = false;

void setup() {
  size(1000, 700);
  fm = new FilterManager();
  
  // file picker use C:\Users\huhud\OneDrive\Documents\Processing\sketch_Photoshop
  selectInput("Choose an image to edit:", "fileSelected");
  
  textSize(20);
}

void draw() {
  background(30);

  if (!imageLoaded) {
    fill(255);
    text("Waiting for image selection...", 20, height - 20);
    return;
  }

  image(working, 0, 0);
  fill(0);
 text("1:Black and White, 2:Saturation, 3:Blur, U:Undo, R:Reset, S:Save Image", 20, height - 20);
}

void fileSelected(File selection) {
  if (selection == null) {
    println("No file selected. Please restart the program.");
    exit();
    return;
  }

  println("Loading image: " + selection.getAbsolutePath());
  original = loadImage(selection.getAbsolutePath());

  if (original == null) {
    println("Invalid image file, please restart and choose a valid image.");
    exit();
    return;
  }

  // Resize to fit 
  original.resize(width, height);
  working = original.copy();
  imageLoaded = true;
}

void keyPressed() {
  if (!imageLoaded) return;

  if (key == '1' || key == '2' || key == '3') {
    history.add(working.copy());
  }

  if (key == '1') {
    working = fm.apply(new BlackandwhiteFilter(), working);
  }

  if (key == '2') {
    working = fm.apply(new SaturationFilter(1.3), working);
  }

  if (key == '3') {
    working = fm.apply(new BlurFilter(), working);
  }

  if (key == 'u' || key == 'U') {
    undo();
  }

  if (key == 'r' || key == 'R') {
    working = original.copy();
    history.clear();
  }
  
  if (key == 's' || key == 'S') {
  autoSaveImage();
}
}

void undo() {
  if (history.size() > 0) {
    working = history.remove(history.size() - 1);
  }
}

class FilterManager {

  PImage apply(Filter f, PImage img) {
    PImage result = createImage(img.width, img.height, RGB);

    img.loadPixels();
    result.loadPixels();

    for (int i = 0; i < img.pixels.length; i++) {
      result.pixels[i] = f.applyToPixel(img, i);
    }

    result.updatePixels();
    return result;
  }
}

interface Filter {
  int applyToPixel(PImage img, int index);
}

class BlackandwhiteFilter implements Filter {

  public int applyToPixel(PImage img, int i) {
    color c = img.pixels[i];
    float r = red(c);
    float g = green(c);
    float b = blue(c);

    float avg = (r + g + b) / 3.0;

    return color(avg, avg, avg);
  }
}

class SaturationFilter implements Filter {

  float factor;

  SaturationFilter(float factor) {
    this.factor = factor;
  }

  public int applyToPixel(PImage img, int i) {
    color c = img.pixels[i];
    float r = red(c);
    float g = green(c);
    float b = blue(c);

    float avg = (r + g + b) / 3.0;
    r = avg + (r - avg) * factor;
    g = avg + (g - avg) * factor;
    b = avg + (b - avg) * factor;

    return color(constrain(r, 0, 255),
                 constrain(g, 0, 255),
                 constrain(b, 0, 255));
  }
}

class BlurFilter implements Filter {

  public int applyToPixel(PImage img, int index) {

    int x = index % img.width;
    int y = index / img.width;

    float sumR = 0;
    float sumG = 0;
    float sumB = 0;
    int count = 0;

    // 3x3 
    for (int dx = -1; dx <= 1; dx++) {
      for (int dy = -1; dy <= 1; dy++) {

        int nx = x + dx;
        int ny = y + dy;

        // Skip out of bounds pixels
        if (nx < 0 || ny < 0 || nx >= img.width || ny >= img.height) {
          continue;
        }

        int neighborIndex = ny * img.width + nx;
        color c = img.pixels[neighborIndex];

        sumR += red(c);
        sumG += green(c);
        sumB += blue(c);

        count++;
      }
    }

    return color(sumR/count, sumG/count, sumB/count);
  }
}

void autoSaveImage() {
  File saveFolder = new File(sketchPath("savedImages"));
  if (!saveFolder.exists()) {
    saveFolder.mkdir();
  }

  // Auto filename
  String fileName = "edit_" + nf(saveCounter, 3) + ".png";
  String fullPath = saveFolder.getAbsolutePath() + "/" + fileName;

  println("Saving to: " + fullPath);

  // Save 
  working.save(fullPath);

  saveCounter++;
}

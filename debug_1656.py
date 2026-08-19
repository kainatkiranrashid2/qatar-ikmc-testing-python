import cv2
import numpy as np
from utils import preprocess_image, group_circles_by_row

path = r"C:\Users\Administrator\Desktop\IKMC 2026\Qatar IKMC\AnwerSheets converted\39\39-1.jpg"

img = cv2.imread(path)
print(f"Image: {img.shape[1]}x{img.shape[0]}")

h, w = img.shape[0], img.shape[1]
x1 = round(180/1656 * w)
y  = round(1099/2338 * h)
rw = round(500/1656 * w)
rh = round(1005/2338 * h)

crop = img[y:y+rh, x1:x1+rw]
resized, gray, canny = preprocess_image(crop, 700, 850)

contours, _ = cv2.findContours(canny, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
print(f"Total contours: {len(contours)}")

areas = sorted([cv2.contourArea(c) for c in contours], reverse=True)[:20]
print(f"Top 20 contour areas: {[round(a) for a in areas]}")

# Check circularity of top contours
print("\nTop contours with circularity:")
for cnt in contours:
    area = cv2.contourArea(cnt)
    if area > 1000:
        perim = cv2.arcLength(cnt, True)
        circ = 4 * 3.14159 * area / (perim * perim + 1e-5)
        print(f"  area={round(area)}, circ={round(circ,2)}")

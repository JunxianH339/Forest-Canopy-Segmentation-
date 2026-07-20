# Forest Canopy Segmentation Pipeline

A computer vision pipeline for segmenting ground-based forest canopy images and estimating canopy coverage using both classical image processing and deep learning.

This project was completed as part of my MSc Data Science dissertation at Lancaster University.

---

## Project Overview

Monitoring forest canopy is important for understanding woodland health, climate change, and diseases such as Ash Dieback. Traditional field surveys are labour-intensive, motivating the development of automated image analysis techniques.

This project investigates a range of segmentation approaches—from rule-based image processing to convolutional neural networks—to build an automated pipeline capable of estimating canopy coverage from upward-facing forest photographs.

---

## Features

- Image quality assessment
  - Blur detection
  - Sun glare detection
  - Image enhancement (CLAHE)
  - Bilateral filtering

- Classical image segmentation
  - Otsu Thresholding
  - Adaptive Thresholding
  - HSV/LAB colour segmentation
  - K-Means clustering
  - Superpixel-assisted clustering
  - Segment Anything Model (SAM) evaluation

- Deep Learning
  - ResNet-50 classifier for identifying challenging images
  - Pseudo-label generation
  - U-Net semantic segmentation

- Statistical Analysis
  - Canopy coverage estimation
  - Ecological analysis using image-derived canopy metrics

---

## Pipeline

Dataset
→ Image Quality Filtering
→ Image Enhancement
→ Classical Segmentation
→ Pseudo-label Generation
→ U-Net Training
→ Canopy Coverage Estimation
→ Statistical Analysis

---

## Technologies

- Python
- OpenCV
- PyTorch
- NumPy
- Scikit-learn
- Pandas
- Matplotlib
- Segment Anything (SAM)

---

## Results

The project compared multiple segmentation techniques on over 1,700 woodland canopy photographs.

Key findings include:

- Otsu Thresholding was an effective baseline for high-quality images.
- Colour-based clustering produced useful pseudo-labels for unlabeled datasets.
- A U-Net segmentation model significantly outperformed the generated pseudo-labels.
- The resulting segmentation pipeline produced reliable canopy coverage estimates suitable for ecological analysis.
- No statistically significant relationship was found between canopy coverage estimates and Ash Dieback presence within the available dataset.

---

## Future Improvements

- Increase manually labelled training data
- Improve pseudo-mask generation
- Investigate transformer-based segmentation models
- Improve robustness under strong lighting variation
- Extend the pipeline to multi-class canopy segmentation

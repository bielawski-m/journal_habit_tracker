import 'dart:math';

class KernelDensityEstimation {
  double gaussianKernel(double x) {
    return (exp(pow(-x, 2) / 2)) / sqrt(2 * pi);
  }
}

// https://www.youtube.com/watch?v=6sGOMbC5xdE -> explains the summation very well, making the other one understandable
// incredibly useful - https://towardsdatascience.com/kernel-density-estimation-explained-step-by-step-7cc5b5bc4517/
// plan - list of values for a week (1 week = 10080 min therefore 2016 intervals of 5min in a week)
// this list of values calculated with a gaussian kernel kde
// from this, pick out x (where x is the completions_goal) of the top values (as long as they don't coincide on the same day - split list into 7 separate lists and pick out num 1 peaks for x lists)

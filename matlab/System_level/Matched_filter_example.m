clear all; close all; clc;
% A template is given
temp = 1*ones(10,1);

% Create a matched filter based on the template
b = flipud(temp(:));

% For testing the matched filter, create a random signal which
% contains a match for the template at some time index
x = [temp(:); 1*randn(100,1); temp(:); 1*randn(300,1)];
n = 1:length(x);

% Process the signal with the matched filter
y = filter(b,1,x);

% Set a detection threshold (exmaple used is 90% of template)
thresh = 0.9

% Compute normalizing factor
u = temp.'*temp;

% Find matches
matches = n(y>thresh*u);

% Plot the results
subplot(4,1,1)
plot(n,[zeros(110,1); temp(:); zeros(300,1)])
subplot(4,1,2)
plot(n,x)
subplot(4,1,3)
plot(n, [zeros(110,1); b(:); zeros(300,1)])
subplot(4,1,4)
plot(n,y,'b', n(matches), y(matches), 'ro');

% Print the results to the console
display(matches);
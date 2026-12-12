function z = complex_noise(varargin)
z = complex(randn(varargin{:}),randn(varargin{:}))/sqrt(2);
end
